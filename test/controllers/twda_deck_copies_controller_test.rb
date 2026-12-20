require "test_helper"

class TwdaDeckCopiesControllerTest < ActionDispatch::IntegrationTest
  TWDA_TABLES = %w[twda_events twda_decks twda_deck_cards twda_archetype_disciplines].freeze

  setup do
    @user = users(:one)
    @other = users(:two)
    @vampire = Card.create!(id: 201_393, kind: :crypt, name: "Tupdog", card_type: "Vampire")
    @magnum = Card.create!(id: 100_001, kind: :library, name: ".44 Magnum", card_type: "Equipment")
    event = Twda::Event.create!(name: "La Marató 2021", date: "2021-12-19", identity_key: "marato")
    @twda = Twda::Deck.create!(external_id: "10009", name: "4 Tupdog", player: "Arnau", event:)
    line(0, 201_393, @vampire, 12, kind: "crypt")
    line(1, 100_001, @magnum, 4)
    line(2, 999_001, nil, 3, name: "Ghost Card", suffix: "(Adv)")
  end

  def line(position, external_card_id, card, count, kind: "library", name: "Card #{external_card_id}", suffix: nil)
    @twda.deck_cards.create!(card:, external_card_id:, kind:, count:, position:, printed_name: name, suffix:)
  end

  def snapshot
    TWDA_TABLES.index_with { |table| ActiveRecord::Base.connection.select_rows("SELECT * FROM #{table} ORDER BY id") }
  end

  def cells(selector) = css_select(selector).map { _1.text.squish }

  # --- TWDA-24 ---------------------------------------------------------------

  test "a visitor is sent to the login on new and create and nothing is created (TWDA-24)" do
    assert_no_difference [ "Deck.count", "DeckCard.count" ] do
      get new_twda_deck_copy_path("10009")
      assert_redirected_to new_session_path
      post twda_deck_copy_path("10009")
      assert_redirected_to new_session_path
    end
  end

  # --- TWDA-23 ---------------------------------------------------------------

  test "new previews the copy and lists the omitted lines without creating anything (TWDA-23)" do
    sign_in_as @user
    before = snapshot

    assert_no_difference [ "Deck.count", "DeckCard.count" ] do
      get new_twda_deck_copy_path("10009")
    end

    assert_response :success
    assert_select "strong", text: "4 Tupdog"
    assert_includes cells("p"), "Serão copiadas 2 linhas (16 cartas no total) do catálogo para o novo deck."
    assert_includes cells("h2"), "1 linha omitida"
    assert_equal [ "Ghost Card (Adv) 999001 3" ], cells("tbody tr")
    assert_select "form[action=?] button[type=submit]", twda_deck_copy_path("10009")
    assert_equal before, snapshot
  end

  test "new for a deck with no resolved line has the message and no confirm button (TWDA-23)" do
    @twda.deck_cards.update_all(card_id: nil)
    sign_in_as @user

    get new_twda_deck_copy_path("10009")

    assert_response :success
    assert_select "p[role=alert]", text: "Nenhuma linha deste deck está no catálogo; não há o que copiar."
    assert_select "main form", count: 0
    assert_equal 3, cells("tbody tr").size
  end

  # --- TWDA-22 ---------------------------------------------------------------

  test "create builds a private deck of the current user with the resolved lines and reports the omitted ones (TWDA-22)" do
    sign_in_as @user
    before = snapshot

    assert_difference [ -> { @user.decks.count }, -> { Deck::TwdaOrigin.count } ], 1 do
      post twda_deck_copy_path("10009")
    end

    deck = @user.decks.order(:id).last
    origin = Deck::TwdaOrigin.sole
    assert_equal [ deck.id, @twda.id, "10009", "4 Tupdog", 1, 3 ],
                 origin.attributes.values_at(*%w[deck_id twda_deck_id twda_external_id twda_name unrecognized_cards unrecognized_copies])
    assert_redirected_to deck_path(deck)
    assert_equal [ "4 Tupdog", false, @user.id ], [ deck.name, deck.public, deck.user_id ]
    assert_equal [ [ 100_001, 4 ], [ 201_393, 12 ] ], deck.deck_cards.order(:card_id).pluck(:card_id, :quantity)
    assert_equal "Deck criado com 2 linhas; 1 linha omitida por não estar no catálogo.", flash[:notice]
    assert_equal before, snapshot

    sign_out
    sign_in_as @other
    get deck_path(deck)
    assert_response :not_found
    assert_equal 0, @other.decks.count
  end

  test "create twice makes two independent decks" do
    sign_in_as @user

    assert_difference [ -> { @user.decks.count }, -> { Deck::TwdaOrigin.count } ], 2 do
      2.times { post twda_deck_copy_path("10009") }
    end

    assert_equal @user.decks.order(:id).ids, Deck::TwdaOrigin.order(:deck_id).pluck(:deck_id)
  end

  test "an empty-name deck is copied with the pt-BR fallback name" do
    @twda.update!(name: "")
    sign_in_as @user

    post twda_deck_copy_path("10009")

    assert_equal "Deck sem nome de Arnau", @user.decks.order(:id).last.name
  end

  test "create with no resolved line is 422, writes nothing and shows the message (edge TWDA-23)" do
    @twda.deck_cards.update_all(card_id: nil)
    sign_in_as @user

    assert_no_difference [ "Deck.count", "DeckCard.count", "Deck::TwdaOrigin.count" ] do
      post twda_deck_copy_path("10009")
    end

    assert_response :unprocessable_content
    assert_select "p[role=alert]", text: /não há o que copiar/
  end

  test "an unknown external id is a 404 on new and create" do
    sign_in_as @user

    get new_twda_deck_copy_path("nope")
    assert_response :not_found
    assert_select "h1", text: "Deck não encontrado"

    assert_no_difference "Deck.count" do
      post twda_deck_copy_path("nope")
    end
    assert_response :not_found
  end

  test "the TWDA deck page offers the copy action" do
    get twda_deck_path("10009")

    assert_select "a[href=?]", new_twda_deck_copy_path("10009"), text: "Copiar para meus decks"
  end

  test "STRAT-27 copying a TWDA deck classifies the new user deck" do
    reset_strategy_config!
    strategy_deck_cards
    bleeder = Twda::Deck.create!(external_id: "20001", name: "Bleeder", event: @twda.event)
    bleed_deck_quantities.each_with_index do |(card_id, count), position|
      card = Card.find(card_id)
      bleeder.deck_cards.create!(card:, external_card_id: card_id, kind: card.kind, count:, position:, printed_name: card.name)
    end
    sign_in_as @user

    post twda_deck_copy_path("20001")

    deck = @user.decks.order(:id).last
    assert_equal bleed_deck_quantities.sort, deck.deck_cards.order(:card_id).pluck(:card_id, :quantity)
    assert_equal [ "classified", strategy("bleed").id ], deck.values_at(:strategy_state, :auto_strategy_id)
  end
end
