require "test_helper"

class DecksControllerTest < ActionDispatch::IntegrationTest
  setup do
    @one = users(:one)
    @two = users(:two)
    @vampire = Card.create!(id: 200_001, kind: :crypt, name: "Alan Sovereign", card_type: "Vampire", crypt_group: "3")
    @action = Card.create!(id: 100_001, kind: :library, name: "Abactor", card_type: "Action")
  end

  test "requires a session for the list, the form and creation (DECK-05)" do
    get decks_path
    assert_redirected_to new_session_path

    get new_deck_path
    assert_redirected_to new_session_path

    assert_no_difference -> { Deck.count } do
      post decks_path, params: { deck: { name: "Anon" } }
    end
    assert_redirected_to new_session_path
  end

  test "creates a private deck owned by the signed-in user and redirects to it (DECK-01)" do
    sign_in_as @one

    assert_difference -> { @one.decks.count }, 1 do
      post decks_path, params: { deck: { name: "My Deck", public: "1", user_id: @two.id } }
    end

    deck = @one.decks.sole
    assert_redirected_to deck_path(deck)
    assert_match %r{/decks/#{deck.id}-my-deck\z}, response.location
    assert_equal [ "My Deck", false ], [ deck.name, deck.public ]
    assert_equal 0, @two.decks.count
  end

  test "rejects an invalid name with 422 and a pt-BR message" do
    sign_in_as @one

    [ "", "x" * 101, "two\nlines" ].each do |name|
      assert_no_difference -> { Deck.count } do
        post decks_path, params: { deck: { name: } }
      end
      assert_response :unprocessable_content, "name #{name.inspect}"
      assert_select "ul li", /Nome/
      assert_select "form input[name='deck[name]']"
    end
  end

  test "shows the new deck form" do
    sign_in_as @one

    get new_deck_path

    assert_response :success
    assert_select "h1", "Novo deck"
    assert_select "form[action=?] input[name='deck[name]']", decks_path
  end

  test "lists only the signed-in user's decks, most recently updated first (DECK-03)" do
    old = Deck.create!(user: @one, name: "Old deck", updated_at: 2.days.ago)
    recent = Deck.create!(user: @one, name: "Recent deck", public: true, updated_at: 1.hour.ago)
    Deck.create!(user: @two, name: "Other deck")
    sign_in_as @one

    get decks_path

    assert_response :success
    assert_select "h1", "Meus decks"
    assert_select "tbody tr", 2
    assert_select "tbody tr:nth-child(1) td:nth-child(1) a[href=?]", deck_path(recent), "Recent deck"
    assert_select "tbody tr:nth-child(1) td:nth-child(2)", "Público"
    assert_select "tbody tr:nth-child(2) td:nth-child(1) a[href=?]", deck_path(old), "Old deck"
    assert_select "tbody tr:nth-child(2) td:nth-child(2)", "Privado"
    assert_no_match "Other deck", response.body
  end

  test "shows the empty state with a link to create a deck" do
    sign_in_as @one
    Deck.create!(user: @two, name: "Other deck")

    get decks_path

    assert_response :success
    assert_select "p", /Você ainda não tem decks/
    assert_select "a[href=?]", new_deck_path, text: "Crie seu primeiro deck"
    assert_select "tbody", 0
  end

  test "shows section totals and the legal or illegal badge" do
    legal = Deck.create!(user: @one, name: "Legal deck")
    legal.deck_cards.create!(card: @vampire, quantity: 12)
    legal.deck_cards.create!(card: @action, quantity: 60)
    draft = Deck.create!(user: @one, name: "Draft deck")
    draft.deck_cards.create!(card: @action, quantity: 3)
    draft.update_column(:updated_at, 1.day.ago)
    sign_in_as @one

    get decks_path

    assert_select "tbody tr:nth-child(1)" do
      assert_select "td:nth-child(3)", "12"
      assert_select "td:nth-child(4)", "60"
      assert_select "td:nth-child(5)", "Legal"
    end
    assert_select "tbody tr:nth-child(2)" do
      assert_select "td:nth-child(3)", "0"
      assert_select "td:nth-child(4)", "3"
      assert_select "td:nth-child(5)", "Ilegal"
    end
  end

  test "the layout shows the decks link only with a session" do
    get cards_path
    assert_select "nav a[href=?]", decks_path, 0

    sign_in_as @one
    get cards_path
    assert_select "nav a[href=?]", decks_path, text: "Meus decks"
  end
end
