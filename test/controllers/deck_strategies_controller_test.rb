require "test_helper"

class DeckStrategiesControllerTest < ActionDispatch::IntegrationTest
  setup do
    reset_strategy_config!
    @one = users(:one)
    @two = users(:two)
    @cards = strategy_deck_cards
    @deck = Deck.create!(user: @one, name: "Bleeder")
    @deck.replace_lines!(bleed_deck_quantities)
  end

  def snapshot(deck = @deck)
    deck = Deck.find(deck.id)
    [ deck.strategy_state, deck.auto_strategy_id, deck[:strategy_corrected], deck.corrected_strategy_id, Strategy::CorrectionAudit.count ]
  end

  def pending!(deck = @deck) = deck.update_columns(strategy_state: "pending", auto_strategy_id: nil)

  def displayed_strategy = css_select("#deck-strategy-value").map { _1.text.squish }

  def classify_button? = css_select("form[action='#{classify_deck_strategy_path(@deck)}']").any?

  # --- STRAT-28 --------------------------------------------------------------

  test "STRAT-28 the owner's Identificar estratégia classifies an eligible deck with the active configuration" do
    pending!
    sign_in_as @one

    post classify_deck_strategy_path(@deck)

    assert_redirected_to deck_path(@deck)
    assert_equal "Estratégia identificada com a configuração atual.", flash[:notice]
    assert_equal [ "classified", strategy("bleed").id ], snapshot.first(2)
    follow_redirect!
    assert_equal [ "Bleed" ], displayed_strategy

    strategy("bleed").update!(active: false)
    post classify_deck_strategy_path(@deck)
    assert_equal [ "classified", nil ], snapshot.first(2)
    follow_redirect!
    assert_equal [ "Sem estratégia definida" ], displayed_strategy
  end

  test "STRAT-28 an ineligible deck loses its automatic category, hides a kept correction and lists the violations and banned cards" do
    Strategy::Correction.set!(@deck, "vote", actor: @one)
    @deck.deck_cards.find_by!(card: @cards[:vampire]).update_columns(quantity: 11)
    @cards[:filler].update!(banned: "2030")
    @cards[:bleed].update!(banned: "1999")
    sign_in_as @one

    post classify_deck_strategy_path(@deck)

    assert_response :unprocessable_content
    assert_equal [ "ineligible", nil, true, strategy("vote").id, 1 ], snapshot
    assert_select "[role=alert] li", "A cripta tem 11 cartas; o mínimo é 12."
    assert_select "[role=alert] li", "Cartas banidas: Strategy Bleed, Strategy Filler"
    assert_equal [], displayed_strategy
    assert_select "select[name=strategy]", count: 0
  end

  test "STRAT-28 another user gets not found and a visitor is sent to sign in, with nothing written" do
    pending!
    before = snapshot

    post classify_deck_strategy_path(@deck)
    assert_redirected_to new_session_path

    sign_in_as @two
    post classify_deck_strategy_path(@deck)
    assert_response :not_found
    assert_equal before, snapshot
  end

  # --- STRAT-30 --------------------------------------------------------------

  test "STRAT-30 the owner sees the category of a private deck in its own section, apart from the lines" do
    sign_in_as @one

    get deck_path(@deck)

    assert_response :success
    assert_select "section.deck-strategy h2", "Estratégia"
    assert_equal [ "Bleed" ], displayed_strategy
    assert classify_button?
  end

  test "STRAT-30 a visitor and another user read the category of a public deck without owner controls; a private deck is not found" do
    @deck.update!(public: true)

    get deck_path(@deck)
    assert_equal [ "Bleed" ], displayed_strategy
    assert_not classify_button?
    assert_select "select[name=strategy]", count: 0

    sign_in_as @two
    get deck_path(@deck)
    assert_equal [ "Bleed" ], displayed_strategy
    assert_not classify_button?

    @deck.update!(public: false)
    get deck_path(@deck)
    assert_response :not_found
  end

  test "STRAT-30 a deck never classified shows no category and offers the owner Identificar estratégia" do
    pending!
    @deck.update!(public: true)

    get deck_path(@deck)
    assert_equal [], displayed_strategy
    assert_select "section.deck-strategy", count: 0

    sign_in_as @one
    get deck_path(@deck)
    assert_equal [], displayed_strategy
    assert classify_button?
    assert_select "section.deck-strategy button", "Identificar estratégia"
  end

  test "STRAT-30 the deck list has no category filter or column" do
    sign_in_as @one

    get decks_path(strategy: "bleed")

    assert_response :success
    assert_select "select[name=strategy]", count: 0
    assert_select "th", text: "Estratégia", count: 0
    assert_select "td", text: "Bleed", count: 0
  end

  # --- STRAT-32 --------------------------------------------------------------

  test "STRAT-32 the owner corrects, changes and removes the category with an audit per change" do
    sign_in_as @one

    patch deck_strategy_path(@deck), params: { strategy: "vote" }
    assert_redirected_to deck_path(@deck)
    assert_equal "Correção da estratégia salva.", flash[:notice]
    follow_redirect!
    assert_equal [ "Vote corrigida" ], displayed_strategy

    patch deck_strategy_path(@deck), params: { strategy: "none" }
    follow_redirect!
    assert_equal [ "Sem estratégia definida corrigida" ], displayed_strategy

    delete deck_strategy_path(@deck)
    assert_equal "Correção removida; vale a estratégia automática.", flash[:notice]
    follow_redirect!
    assert_equal [ "Bleed" ], displayed_strategy

    assert_equal [ [ @one.id, nil, @deck.id, "create", "bleed", "bleed", "vote" ],
                   [ @one.id, nil, @deck.id, "update", "bleed", "vote", nil ],
                   [ @one.id, nil, @deck.id, "remove", "bleed", nil, "bleed" ] ],
                 Strategy::CorrectionAudit.order(:id).map { _1.attributes.values_at(*%w[actor_id twda_external_id deck_id action prior_automatic prior_effective resulting_effective]) }
  end

  test "STRAT-32 another user and a visitor cannot correct or remove, and nothing is written" do
    Strategy::Correction.set!(@deck, "vote", actor: @one)
    @deck.update!(public: true)
    before = snapshot

    patch deck_strategy_path(@deck), params: { strategy: "wall" }
    assert_redirected_to new_session_path
    delete deck_strategy_path(@deck)
    assert_redirected_to new_session_path

    sign_in_as @two
    patch deck_strategy_path(@deck), params: { strategy: "wall" }
    assert_response :not_found
    delete deck_strategy_path(@deck)
    assert_response :not_found
    assert_equal before, snapshot
  end

  test "STRAT-32 an ineligible deck refuses correction and removal with 422 and the violations, writing nothing" do
    Strategy::Correction.set!(@deck, "vote", actor: @one)
    @deck.deck_cards.find_by!(card: @cards[:filler]).update!(quantity: 30)
    before = snapshot
    sign_in_as @one

    patch deck_strategy_path(@deck), params: { strategy: "wall" }
    assert_response :unprocessable_content
    assert_select "[role=alert] li", "A biblioteca tem 50 cartas; o mínimo é 60."

    delete deck_strategy_path(@deck)
    assert_response :unprocessable_content
    assert_select "[role=alert] li", "A biblioteca tem 50 cartas; o mínimo é 60."
    assert_equal before, snapshot
    assert_equal [ "ineligible", nil, true, strategy("vote").id ], before.first(4)
  end

  test "STRAT-32 a card banned after the last classification blocks the correction" do
    @cards[:vampire].update!(banned: "2026")
    sign_in_as @one

    patch deck_strategy_path(@deck), params: { strategy: "vote" }

    assert_response :unprocessable_content
    assert_select "[role=alert] li", "Cartas banidas: Strategy Vampire"
    assert_equal [ "classified", strategy("bleed").id, false, nil, 0 ], snapshot
  end

  test "STRAT-32 a suspended correction resumes when the deck is eligible again" do
    Strategy::Correction.set!(@deck, "vote", actor: @one)
    line = @deck.deck_cards.find_by!(card: @cards[:filler])
    sign_in_as @one

    patch deck_card_path(@deck, line), params: { deck_card: { quantity: 30 } }
    follow_redirect!
    assert_equal [], displayed_strategy

    patch deck_card_path(@deck, line), params: { deck_card: { quantity: 40 } }
    follow_redirect!
    assert_equal [ "Vote corrigida" ], displayed_strategy
  end

  # --- LAY-75 ----------------------------------------------------------------

  test "LAY-75 the owner sees the strategy as a pill in the header and the controls with Salvar, with Remover only once corrected" do
    sign_in_as @one

    get deck_path(@deck)

    assert_select ".deck-page-header .deck-page-title #deck-strategy-value.deck-badge--strategy", text: "Bleed"
    assert_select ".deck-page-header section.deck-strategy form[action=?] select[name=strategy]", deck_strategy_path(@deck)
    assert_select ".deck-page-header section.deck-strategy button[type=submit]", text: "Salvar"
    assert_select ".deck-page-header section.deck-strategy form[action=?] button", deck_strategy_path(@deck), text: "Remover", count: 0
    assert_select ".deck-page-header section.deck-strategy button", text: "Identificar estratégia"

    Strategy::Correction.set!(@deck, "vote", actor: @one)
    get deck_path(@deck)

    assert_select "#deck-strategy-value", text: "Vote corrigida"
    assert_select "#deck-strategy-value .badge", "corrigida"
    assert_select ".deck-page-header section.deck-strategy button", text: "Remover"
  end

  test "LAY-75 a visitor and another user see only the strategy pill, without controls" do
    Strategy::Correction.set!(@deck, "vote", actor: @one)
    @deck.update!(public: true)

    [ nil, @two ].each do |viewer|
      sign_in_as viewer if viewer
      get deck_path(@deck)

      assert_select ".deck-page-header #deck-strategy-value", text: "Vote corrigida"
      assert_select "section.deck-strategy", count: 0
      assert_select "select[name=strategy]", count: 0
      assert_not classify_button?
    end
  end

  test "LAY-75 the 422 of the strategy still renders the whole page with the header and the problems" do
    @deck.deck_cards.find_by!(card: @cards[:filler]).update!(quantity: 30)
    sign_in_as @one

    post classify_deck_strategy_path(@deck)

    assert_response :unprocessable_content
    assert_select ".deck-page-header h1", "Bleeder"
    assert_select ".deck-page-actions a", text: "Editar"
    assert_select "section.deck-strategy [role=alert] li", "A biblioteca tem 50 cartas; o mínimo é 60."
  end
end
