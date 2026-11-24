require "test_helper"

class DeckCardsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @one = users(:one)
    @two = users(:two)
    @deck = Deck.create!(user: @one, name: "My Deck")
    @vampire = Card.create!(id: 200_001, kind: :crypt, name: "Alan Sovereign", card_type: "Vampire", crypt_group: "3", capacity: 5)
    @action = Card.create!(id: 100_001, kind: :library, name: "Abactor", card_type: "Action")
  end

  def add(card, quantity: 1, deck: @deck)
    post deck_cards_path, params: { deck_card: { deck_id: deck.id, card_id: card.id, quantity: } }
  end

  test "adding a card redirects to the deck page, which shows the rules still violated (DECK-10)" do
    sign_in_as @one

    add(@action, quantity: 3)

    assert_redirected_to deck_path(@deck)
    assert_equal "Carta adicionada ao deck.", flash[:notice]

    follow_redirect!
    assert_response :success
    assert_select "li", "A cripta tem 0 cartas; o mínimo é 12."
    assert_select "li", "A biblioteca tem 3 cartas; o mínimo é 60."
  end

  test "crypt and library cards land in their sections and adding again increments (DECK-02)" do
    sign_in_as @one

    add(@vampire, quantity: 2)
    add(@action, quantity: 4)
    assert_equal [ [ "crypt", 2 ], [ "library", 4 ] ], @deck.deck_cards.includes(:card).map { [ _1.section, _1.quantity ] }.sort

    assert_no_difference -> { DeckCard.count } do
      add(@action, quantity: 5)
    end
    assert_equal 9, @deck.deck_cards.find_by!(card: @action).quantity

    get deck_path(@deck)
    assert_select "table:nth-of-type(1) tbody tr", 1
    assert_select "table:nth-of-type(2) tbody tr td:nth-child(1)", "9"
  end

  test "rejects an invalid quantity with 422, pt-BR message and no change (DECK-02)" do
    sign_in_as @one

    [ "0", "1000", "1.5", "-1", "abc", "" ].each do |quantity|
      assert_no_difference -> { DeckCard.count } do
        add(@action, quantity:)
      end
      assert_response :unprocessable_content, "quantity #{quantity.inspect}"
      assert_select "ul li", /Quantidade/
      assert_select "h1", @action.name
    end
  end

  test "rejects a sum past 999 and keeps the stored quantity (DECK-02)" do
    @deck.deck_cards.create!(card: @action, quantity: 998)
    sign_in_as @one

    add(@action, quantity: 2)

    assert_response :unprocessable_content
    assert_equal 998, @deck.deck_cards.sole.quantity
  end

  test "a failed add keeps the chosen deck and quantity in the form" do
    other = Deck.create!(user: @one, name: "Zeta Deck")
    sign_in_as @one

    add(@action, quantity: 1000, deck: other)

    assert_response :unprocessable_content
    assert_select "select[name='deck_card[deck_id]'] option[selected][value=?]", other.id.to_s
    assert_select "input[name='deck_card[quantity]'][value='1000']"
  end

  test "another user's deck id is a 404 and creates no line (DECK-06)" do
    sign_in_as @two

    assert_no_difference -> { DeckCard.count } do
      add(@action)
    end

    assert_response :not_found
    assert_select "a[href=?]", deck_path(@deck), 0
  end

  test "an unknown card is a 404 and creates no line" do
    sign_in_as @one

    assert_no_difference -> { DeckCard.count } do
      post deck_cards_path, params: { deck_card: { deck_id: @deck.id, card_id: 999_999, quantity: 1 } }
    end

    assert_response :not_found
  end

  test "without a session it redirects to sign-in and creates nothing (DECK-05)" do
    assert_no_difference -> { DeckCard.count } do
      add(@action)
    end

    assert_redirected_to new_session_path
  end

  test "the card page lists only the signed-in user's decks in the select" do
    Deck.create!(user: @one, name: "Zeta Deck")
    Deck.create!(user: @two, name: "Their Deck")
    sign_in_as @one

    get card_path(@action)

    assert_response :success
    assert_select "form[action=?]", deck_cards_path do
      assert_select "input[name='deck_card[card_id]'][value=?]", @action.id.to_s
      assert_select "select[name='deck_card[deck_id]'] option", 2
      assert_select "option", "My Deck"
      assert_select "option", "Zeta Deck"
      assert_select "input[name='deck_card[quantity]'][value='1']"
    end
    assert_no_match "Their Deck", response.body
  end

  test "a user without decks sees the create-deck link on the card page" do
    sign_in_as @two

    get card_path(@action)

    assert_response :success
    assert_select "form[action=?]", deck_cards_path, 0
    assert_select "a[href=?]", new_deck_path, "Crie um deck"
  end

  test "a visitor sees the sign-in link on the card page" do
    get card_path(@action)

    assert_response :success
    assert_select "form[action=?]", deck_cards_path, 0
    assert_select "a[href=?]", new_session_path, "Entre para adicionar a um deck"
  end
end
