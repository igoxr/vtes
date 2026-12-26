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
    assert_select "section[aria-labelledby=deck-crypt] li.deck-line", 1
    assert_select "section[aria-labelledby=deck-library] li.deck-line input[type=number][name='deck_card[quantity]'][value='9']", 1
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

  def change(line, quantity, deck: @deck)
    patch deck_card_path(deck, line), params: { deck_card: { quantity: } }
  end

  test "the owner's deck page shows a quantity field and a remove button per line" do
    line = @deck.deck_cards.create!(card: @action, quantity: 4)
    sign_in_as @one

    get deck_path(@deck)

    assert_select "form[action=?] input[name='deck_card[quantity]'][value='4']", deck_card_path(@deck, line)
    assert_select "form[action=?] input[name='_method'][value='delete']", deck_card_path(@deck, line)
  end

  test "update persists the new quantity and redirects to the deck page (DECK-02)" do
    line = @deck.deck_cards.create!(card: @action, quantity: 4)
    sign_in_as @one

    change(line, 7)

    assert_redirected_to deck_path(@deck)
    assert_equal "Quantidade atualizada.", flash[:notice]
    assert_equal 7, line.reload.quantity
  end

  test "update rejects 0, 1000 and non-integers with 422 and keeps the stored value (DECK-02)" do
    line = @deck.deck_cards.create!(card: @action, quantity: 4)
    sign_in_as @one

    [ "0", "1000", "1.5", "abc", "" ].each do |quantity|
      change(line, quantity)

      assert_response :unprocessable_content, "quantity #{quantity.inspect}"
      assert_select "ul li", /Quantidade/
      assert_select "h1", @deck.name
      assert_select "form[action=?] input[name='deck_card[quantity]'][value='4']", deck_card_path(@deck, line)
      assert_equal 4, line.reload.quantity
    end
  end

  test "an update that brings the library to 60 clears library_too_small (DECK-10)" do
    line = @deck.deck_cards.create!(card: @action, quantity: 59)
    sign_in_as @one
    get deck_path(@deck)
    assert_select "li", /A biblioteca tem 59 cartas/

    change(line, 60)
    follow_redirect!

    assert_select "li", { text: /A biblioteca tem/, count: 0 }
  end

  test "destroy removes only that line and leaves other decks unchanged (DECK-02)" do
    line = @deck.deck_cards.create!(card: @action, quantity: 4)
    kept = @deck.deck_cards.create!(card: @vampire, quantity: 2)
    other = Deck.create!(user: @one, name: "Other")
    other_line = other.deck_cards.create!(card: @action, quantity: 5)
    sign_in_as @one

    assert_difference -> { DeckCard.count }, -1 do
      delete deck_card_path(@deck, line)
    end

    assert_redirected_to deck_path(@deck)
    assert_equal "Carta removida do deck.", flash[:notice]
    assert_equal [ kept ], @deck.deck_cards.to_a
    assert_equal 5, other_line.reload.quantity
  end

  test "another user cannot update or remove a line, private or public (DECK-06)" do
    [ false, true ].each do |visibility|
      deck = Deck.create!(user: @one, name: "Theirs #{visibility}", public: visibility)
      line = deck.deck_cards.create!(card: @action, quantity: 4)
      sign_in_as @two

      change(line, 9, deck:)
      assert_response :not_found
      assert_select "a[href=?]", card_path(@action), 0

      assert_no_difference -> { DeckCard.count } do
        delete deck_card_path(deck, line)
        assert_response :not_found
      end
      assert_equal 4, line.reload.quantity
    end
  end

  test "a line of another deck under the owner's deck id is a 404 (DECK-06)" do
    other = Deck.create!(user: @one, name: "Other")
    line = other.deck_cards.create!(card: @action, quantity: 4)
    sign_in_as @one

    change(line, 9)
    assert_response :not_found

    assert_no_difference -> { DeckCard.count } do
      delete deck_card_path(@deck, line)
    end
    assert_response :not_found
    assert_equal 4, line.reload.quantity
  end

  test "without a session update and destroy redirect to sign-in and change nothing (DECK-05)" do
    line = @deck.deck_cards.create!(card: @action, quantity: 4)

    change(line, 9)
    assert_redirected_to new_session_path

    assert_no_difference -> { DeckCard.count } do
      delete deck_card_path(@deck, line)
    end
    assert_redirected_to new_session_path
    assert_equal 4, line.reload.quantity
  end

  test "STRAT-27 adding, changing and removing a line on the deck pages recomputes the strategy category" do
    reset_strategy_config!
    cards = strategy_deck_cards
    @deck.replace_lines!(bleed_deck_quantities.except(cards[:bleed].id))
    sign_in_as @one

    add(cards[:bleed], quantity: 20)
    assert_equal [ "classified", strategy("bleed").id ], @deck.reload.values_at(:strategy_state, :auto_strategy_id)

    line = @deck.deck_cards.find_by!(card: cards[:filler])
    patch deck_card_path(@deck, line), params: { deck_card: { quantity: 30 } }
    assert_equal [ "ineligible", nil ], @deck.reload.values_at(:strategy_state, :auto_strategy_id)

    patch deck_card_path(@deck, line), params: { deck_card: { quantity: 40 } }
    assert_equal [ "classified", strategy("bleed").id ], @deck.reload.values_at(:strategy_state, :auto_strategy_id)

    delete deck_card_path(@deck, @deck.deck_cards.find_by!(card: cards[:vampire]))
    assert_equal [ "ineligible", nil ], @deck.reload.values_at(:strategy_state, :auto_strategy_id)
  end

  test "STRAT-31 a classifier failure while adding a card writes neither the line nor the category" do
    reset_strategy_config!
    @deck.replace_lines!(bleed_deck_quantities)
    before = @deck.deck_cards.order(:card_id).pluck(:card_id, :quantity)
    sign_in_as @one

    with_failing_strategy_config do
      assert_raises(RuntimeError) { add(strategy_deck_cards[:bleed], quantity: 1) }
    end

    assert_equal before, @deck.deck_cards.order(:card_id).pluck(:card_id, :quantity)
    assert_equal [ "classified", strategy("bleed").id ], @deck.reload.values_at(:strategy_state, :auto_strategy_id)
  end

  test "LAY-63 and LAY-84 the owner's line has the labelled steppers, the quantity field, and a remove button named for the card" do
    line = @deck.deck_cards.create!(card: @action, quantity: 4)
    sign_in_as @one

    get deck_path(@deck)

    controls = css_select("li.deck-line .deck-line-controls").sole
    assert_equal "Quantidade de Abactor", controls["aria-label"]
    decrease, increase = controls.css("form.button_to").first(2)
    assert_equal [ "Diminuir quantidade", "3", "patch", deck_card_path(@deck, line) ],
                 [ decrease.at_css("button")["aria-label"], decrease.at_css("input[name='deck_card[quantity]']")["value"], decrease.at_css("input[name=_method]")["value"], decrease["action"] ]
    assert_equal [ "Aumentar quantidade", "5" ], [ increase.at_css("button")["aria-label"], increase.at_css("input[name='deck_card[quantity]']")["value"] ]
    assert_select "li.deck-line .deck-line-controls form input[type=number][aria-label=Quantidade][min='1'][max='999'][value='4']"
    assert_select "li.deck-line .deck-line-controls form.button_to[data-turbo-confirm=?] button[aria-label=?][title=?] > svg.icon-trash",
                  "Remover esta carta do deck?", "Remover Abactor", "Remover Abactor"
    assert_select "li.deck-line .deck-line-controls svg.icon-x-lg", 0
    assert_select "li.deck-line .deck-line-controls button[disabled]", 0
  end

  test "LAY-63 the decrease is disabled at 1 and the increase at 999" do
    low = @deck.deck_cards.create!(card: @action, quantity: 1)
    high = @deck.deck_cards.create!(card: @vampire, quantity: 999)
    sign_in_as @one

    get deck_path(@deck)

    assert_select "form[action=?] button[aria-label='Diminuir quantidade'][disabled]", deck_card_path(@deck, low)
    assert_select "form[action=?] button[aria-label='Aumentar quantidade']:not([disabled])", deck_card_path(@deck, low)
    assert_select "form[action=?] button[aria-label='Aumentar quantidade'][disabled]", deck_card_path(@deck, high)
    assert_select "form[action=?] button[aria-label='Diminuir quantidade']:not([disabled])", deck_card_path(@deck, high)
  end

  test "LAY-63 the sent step saves the quantity and the page reloads with Quantidade atualizada" do
    line = @deck.deck_cards.create!(card: @action, quantity: 4)
    sign_in_as @one

    patch deck_card_path(@deck, line), params: { deck_card: { quantity: 3 } }
    assert_redirected_to deck_path(@deck)
    follow_redirect!
    assert_equal 3, line.reload.quantity
    assert_equal "Quantidade atualizada.", flash[:notice]
    assert_select "form[action=?] input[type=number][name='deck_card[quantity]'][value='3']", deck_card_path(@deck, line)
  end

  test "LAY-63 an invalid value is a 422 that keeps the previous quantity on the page and shows the line's error" do
    line = @deck.deck_cards.create!(card: @action, quantity: 4)
    sign_in_as @one

    patch deck_card_path(@deck, line), params: { deck_card: { quantity: 1000 } }

    assert_response :unprocessable_content
    assert_equal 4, line.reload.quantity
    assert_select "ul.error li", /Quantidade/
    assert_select "form[action=?] input[type=number][name='deck_card[quantity]'][value='4']", deck_card_path(@deck, line)
    assert_select "form[action=?] button[aria-label='Aumentar quantidade']", deck_card_path(@deck, line)
  end

  test "LAY-133 the owner has the three modes, with the decrease, the field, the increase and the remove button on each line of the crypt and the library, once per card" do
    @deck.deck_cards.create!(card: @vampire, quantity: 2)
    @deck.deck_cards.create!(card: @action, quantity: 4)
    @action.update!(card_type: "Action/Combat")
    @action.card_card_types.create!(card_type: CardType.find_or_create_by!(name: "Combat"))
    sign_in_as @one

    %w[grouped flat banner].each do |view|
      get deck_path(@deck, view:)

      assert_select "input[name=view][value=?][checked][form=deck-filter]", view
      assert_select "label[for^=deck-view-]", 3
      assert_select ".deck-detail--#{view}"
      { "crypt" => 1, "library" => 1 }.each do |kind, count|
        assert_select "section[aria-labelledby=deck-#{kind}] .deck-line-controls", count, "#{view} #{kind}"
      end
      assert_select ".deck-line-controls button[aria-label='Diminuir quantidade']", 2
      assert_select ".deck-line-controls input[type=number][aria-label=Quantidade]", 2
      assert_select ".deck-line-controls button[aria-label='Aumentar quantidade']", 2
      assert_select ".deck-line-controls button[title^=Remover]", 2
    end
  end

  test "LAY-133 a visitor to a public deck sees the modes and no controls" do
    @deck.update!(public: true)
    @deck.deck_cards.create!(card: @action, quantity: 4)

    get deck_path(@deck, view: "banner")

    assert_select "input[name=view][value=banner][checked]"
    assert_select ".deck-line-controls", 0
  end

  test "LAY-134 the steppers, the field and the remove button send the mode and the type, and nothing in the default" do
    line = @deck.deck_cards.create!(card: @action, quantity: 4)
    sign_in_as @one

    get deck_path(@deck, view: "flat", type: "Action")
    assert_select "form[action=?] input[name=view][value=flat]", deck_card_path(@deck, line), count: 4
    assert_select "form[action=?] input[name=type][value=Action]", deck_card_path(@deck, line), count: 4

    get deck_path(@deck)
    assert_select ".deck-line-controls input[name=view], .deck-line-controls input[name=type]", 0
  end

  test "LAY-134 a change or a removal returns to the mode and the type, and the default adds no parameter" do
    line = @deck.deck_cards.create!(card: @action, quantity: 4)
    other = @deck.deck_cards.create!(card: @vampire, quantity: 2)
    sign_in_as @one

    patch deck_card_path(@deck, line), params: { deck_card: { quantity: 3 }, view: "banner", type: "Action" }
    assert_redirected_to deck_path(@deck, view: "banner", type: "Action")
    assert_equal "Quantidade atualizada.", flash[:notice]

    patch deck_card_path(@deck, line), params: { deck_card: { quantity: 5 }, view: "grouped" }
    assert_redirected_to deck_path(@deck)

    patch deck_card_path(@deck, line), params: { deck_card: { quantity: 6 }, view: "tactical", type: "" }
    assert_redirected_to deck_path(@deck)

    delete deck_card_path(@deck, other), params: { view: "flat" }
    assert_redirected_to deck_path(@deck, view: "flat")
    assert_equal "Carta removida do deck.", flash[:notice]
  end

  test "LAY-134 the last card of the filtered type is removed and the page comes back in the same mode and type" do
    line = @deck.deck_cards.create!(card: @action, quantity: 1)
    sign_in_as @one

    delete deck_card_path(@deck, line), params: { view: "flat", type: "Action" }
    assert_redirected_to deck_path(@deck, view: "flat", type: "Action")
    follow_redirect!

    assert_response :success
    assert_equal 0, @deck.deck_cards.count
  end

  test "LAY-134 a failed save shows the page again in the same mode and type with the error and the previous quantity" do
    line = @deck.deck_cards.create!(card: @action, quantity: 4)
    master = Card.create!(id: 100_002, kind: :library, name: "Blood Doll", card_type: "Master")
    @deck.deck_cards.create!(card: master, quantity: 2)
    sign_in_as @one

    patch deck_card_path(@deck, line), params: { deck_card: { quantity: 1000 }, view: "banner", type: "Action" }

    assert_response :unprocessable_content
    assert_equal 4, line.reload.quantity
    assert_select ".deck-detail--banner"
    assert_select "input[name=view][value=banner][checked]"
    assert_select "form[action=?] input[name=type][value=Action]", deck_card_path(@deck, line), minimum: 1
    assert_select "section[aria-labelledby=deck-library] li.deck-line", 1
    assert_select "section[aria-labelledby=deck-library] li.deck-line .deck-line-name a", text: "Abactor"
    assert_select "section[aria-labelledby=deck-library] li.deck-line a", text: "Blood Doll", count: 0
    assert_select "ul.error li", /Quantidade/
    assert_select "form[action=?] input[type=number][value='4']", deck_card_path(@deck, line)
  end

  test "LAY-134 another person's deck is not found, with or without a mode, and nothing changes" do
    line = @deck.deck_cards.create!(card: @action, quantity: 4)
    sign_in_as @two

    patch deck_card_path(@deck, line), params: { deck_card: { quantity: 2 }, view: "flat", type: "Action" }
    assert_response :not_found
    delete deck_card_path(@deck, line), params: { view: "flat" }
    assert_response :not_found
    assert_equal 4, line.reload.quantity
  end

  test "LAY-64 adding, changing and removing a card of another person's deck, public or private, is not found and changes nothing" do
    [ false, true ].each do |visibility|
      deck = Deck.create!(user: @one, name: "Theirs #{visibility}", public: visibility)
      line = deck.deck_cards.create!(card: @action, quantity: 4)
      sign_in_as @two

      assert_no_difference -> { DeckCard.count } do
        add(@vampire, quantity: 2, deck:)
        assert_response :not_found
        patch deck_card_path(deck, line), params: { deck_card: { quantity: 9 } }
        assert_response :not_found
        delete deck_card_path(deck, line)
        assert_response :not_found
      end
      assert_equal 4, line.reload.quantity
      assert_equal [ @action.id ], deck.deck_cards.pluck(:card_id)
      assert_select "a[href=?]", card_path(@action), 0
    end
  end
end
