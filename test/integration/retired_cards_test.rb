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
end
