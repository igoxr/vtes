require "test_helper"

class RetiredCardsTest < ActionDispatch::IntegrationTest
  setup do
    assert import_catalog_fixture.success?
    @card = Card.find(200004)
    @user = users(:one)
    sign_in_as @user
  end

  test "SRC-09 a retired card stays in the deck, the collection and the TWDA list that hold it" do
    deck = Deck.create!(user: @user, name: "Held")
    deck.deck_cards.create!(card: @card, quantity: 3)
    CollectionItem.create!(user: @user, printing: @card.printings.first, quantity: 2)
    event = Twda::Event.create!(identity_key: "e", name: "Evento", date: Date.new(2025, 11, 29))
    twda = Twda::Deck.create!(external_id: "d1", event:, name: "Deck TWDA")
    twda.deck_cards.create!(card: @card, external_card_id: @card.id, kind: "crypt", count: 2, position: 0, printed_name: @card.name)

    crypt = catalog_fixture_entries["vtescrypt.csv"].lines.reject { _1.start_with?("\"200004\"") }.join
    assert import_catalog_fixture("vtescrypt.csv" => crypt).success?
    assert @card.reload.retired_at

    [ deck_path(deck), collection_path, twda_deck_path(twda.external_id) ].each do |path|
      get path
      assert_response :success, path
      assert_select "a[href=?]", card_path(@card), { minimum: 1 }, path
    end
  end

  test "SRC-25 a retired card added to a deck from its card page is accepted and marked" do
    retire_by_reimport
    deck = Deck.create!(user: @user, name: "Held")

    get card_path(@card)
    assert_select "form[action=?]", deck_cards_path
    post deck_cards_path, params: { deck_card: { deck_id: deck.id, card_id: @card.id, quantity: 2 } }

    assert_redirected_to deck_path(deck)
    assert_equal [ [ @card.id, 2 ] ], deck.deck_cards.pluck(:card_id, :quantity)
    follow_redirect!
    assert_select ".deck-line-name .card-retired", "Retirada"
  end

  test "SRC-18 a retired card is added to the collection and marked there and on its card page" do
    retire_by_reimport
    printing = @card.printings.first

    post collection_items_path, params: { collection_item: { printing_id: printing.id, quantity: 2 } }
    assert_equal [ [ printing.id, 2 ] ], @user.collection_items.pluck(:printing_id, :quantity)

    get collection_path
    assert_select ".collection-item-name .card-retired", "Retirada"
    get card_path(@card)
    assert_select ".card-detail-badges .card-retired", "Retirada"
    assert_select "table .card-retired", @card.printings.size
  end

  test "SRC-18 a retired printing of an active card is marked on the printing, not on the card" do
    printing = @card.printings.first
    printing.update!(retired_at: Time.current)
    CollectionItem.create!(user: @user, printing:, quantity: 1)

    get card_path(@card)
    assert_select "table .card-retired", 1
    assert_select ".card-detail-badges .card-retired", 0
    get collection_path
    assert_select ".collection-item-name .card-retired", 1
  end

  test "SRC-18 the text import preview and the imported deck mark a retired card" do
    retire_by_reimport
    deck = Deck.create!(user: @user, name: "Held")
    text = "Crypt\n3x #{Catalog::CardReference.label(@card)}\nLibrary\n"

    post deck_import_path(deck), params: { text: }
    assert_select "#import-crypt .card-retired", "Retirada"
    post confirm_deck_import_path(deck), params: { text: }

    assert_equal [ [ @card.id, 3 ] ], deck.deck_cards.pluck(:card_id, :quantity)
    get deck_path(deck)
    assert_select ".deck-line-name .card-retired", "Retirada"
  end

  test "SRC-18 the CSV import preview and the imported collection mark a retired card" do
    retire_by_reimport
    printing = @card.printings.first
    csv = CSV.generate do |rows|
      rows << %w[set_abbrev card_name quantity condition language card_id]
      rows << [ printing.card_set.abbrev, @card.name, 2, "", "", @card.id ]
    end
    file = Tempfile.create([ "collection", ".csv" ]).tap { _1.write(csv) && _1.close }

    post collection_import_path, params: { file: Rack::Test::UploadedFile.new(file.path, "text/csv") }
    get collection_import_path
    assert_select "td .card-retired", "Retirada"
    post confirm_collection_import_path

    assert_equal [ [ printing.id, 2 ] ], @user.collection_items.pluck(:printing_id, :quantity)
    get collection_path
    assert_select ".collection-item-name .card-retired", "Retirada"
  ensure
    File.delete(file.path) if file
  end

  test "SRC-18 copying a TWDA deck with a retired card accepts it and marks it in the new deck" do
    twda = twda_deck_holding(@card)
    retire_by_reimport

    post twda_deck_copy_path(twda.external_id)

    deck = @user.decks.sole
    assert_equal [ [ @card.id, 2 ] ], deck.deck_cards.pluck(:card_id, :quantity)
    get deck_path(deck)
    assert_select ".deck-line-name .card-retired", "Retirada"
  end

  test "SRC-18 TWDA and precon lists carry no retired mark" do
    precon = Precon.joins(:precon_cards).first
    card = precon.precon_cards.first.card
    twda = twda_deck_holding(card)
    card.update!(retired_at: Time.current)
    card.printings.update_all(retired_at: Time.current)

    [ precon_path(precon), twda_deck_path(twda.external_id) ].each do |path|
      get path
      assert_select "a[href=?]", card_path(card), { minimum: 1 }, path
      assert_select ".card-retired", 0, path
    end
  end

  private
    def retire_by_reimport
      crypt = catalog_fixture_entries["vtescrypt.csv"].lines.reject { _1.start_with?("\"200004\"") }.join
      assert import_catalog_fixture("vtescrypt.csv" => crypt).success?
      assert @card.reload.retired_at
    end

    def twda_deck_holding(card)
      event = Twda::Event.create!(identity_key: "e", name: "Evento", date: Date.new(2025, 11, 29))
      Twda::Deck.create!(external_id: "d1", event:, name: "Deck TWDA").tap do |deck|
        deck.deck_cards.create!(card:, external_card_id: card.id, kind: card.kind, count: 2, position: 0, printed_name: card.name)
      end
    end
end
