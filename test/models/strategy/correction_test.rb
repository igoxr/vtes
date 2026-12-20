require "test_helper"

class Strategy::CorrectionTest < ActiveSupport::TestCase
  setup do
    reset_strategy_config!
    @admin = users(:one)
    event = Twda::Event.create!(identity_key: "e1", name: "Event", date: Date.new(2022, 1, 1))
    @deck = Twda::Deck.create!(external_id: "d1", event:, name: "Deck", auto_strategy: strategy("bleed"))
  end

  def reloaded = Twda::Deck.find(@deck.id)

  def audit_rows
    Strategy::CorrectionAudit.order(:id).map do |audit|
      audit.attributes.values_at(*%w[actor_id twda_external_id deck_id action prior_automatic prior_effective resulting_effective])
    end
  end

  test "STRAT-10 an admin correction to an active strategy becomes the effective category" do
    Strategy::Correction.set!(@deck, "vote", actor: @admin)

    deck = reloaded
    assert_equal [ strategy("vote"), strategy("bleed"), true ], [ deck.effective_strategy, deck.auto_strategy, deck.strategy_corrected? ]
    assert_equal strategy("vote").id, Twda::Deck.with_effective_strategy.find(@deck.id).effective_strategy_id
  end

  test "STRAT-10 a correction to Sem estratégia definida is distinct from no correction" do
    Strategy::Correction.set!(@deck, "none", actor: @admin)

    deck = Twda::Deck.with_effective_strategy.find(@deck.id)
    assert_equal [ nil, true, strategy("bleed").id ], [ deck.effective_strategy_id, deck.strategy_corrected?, deck.auto_strategy_id ]
    assert_nil reloaded.effective_strategy
    assert_equal [ [ "d1", nil ] ], Twda::StrategyCorrection.pluck(:external_id, :strategy_id)
  end

  test "STRAT-10 removing the correction restores the latest automatic value" do
    Strategy::Correction.set!(@deck, "none", actor: @admin)
    @deck.update!(auto_strategy: strategy("wall"))

    Strategy::Correction.remove!(@deck, actor: @admin)

    deck = reloaded
    assert_equal [ strategy("wall"), false ], [ deck.effective_strategy, deck.strategy_corrected? ]
    assert_equal 0, Twda::StrategyCorrection.count
  end

  test "STRAT-10 an inactive or unknown strategy is refused and nothing is written" do
    strategy("rush").update!(active: false)

    [ "rush", "nope", "" ].each do |key|
      assert_raises(Strategy::Correction::InvalidStrategy) { Strategy::Correction.set!(@deck, key, actor: @admin) }
    end
    assert_equal [ 0, 0 ], [ Twda::StrategyCorrection.count, Strategy::CorrectionAudit.count ]
    assert_equal strategy("bleed"), reloaded.effective_strategy
  end

  test "STRAT-10 a strategy deactivated after it was stored stays displayed and effective (P6)" do
    Strategy::Correction.set!(@deck, "vote", actor: @admin)
    strategy("vote").update!(active: false)
    strategy("bleed").update!(active: false)

    assert_equal strategy("vote"), reloaded.effective_strategy
    Strategy::Correction.remove!(@deck, actor: @admin)
    assert_equal strategy("bleed"), reloaded.effective_strategy
  end

  test "STRAT-11 each create, change and removal appends an audit with actor, deck, action and the three values" do
    other = users(:two)

    Strategy::Correction.set!(@deck, "vote", actor: @admin)
    Strategy::Correction.set!(@deck, "none", actor: other)
    Strategy::Correction.remove!(@deck, actor: @admin)

    assert_equal [ [ @admin.id, "d1", nil, "create", "bleed", "bleed", "vote" ],
                   [ other.id, "d1", nil, "update", "bleed", "vote", nil ],
                   [ @admin.id, "d1", nil, "remove", "bleed", nil, "bleed" ] ], audit_rows
    assert Strategy::CorrectionAudit.all.all? { _1.created_at.present? && _1.created_at > 1.minute.ago }
  end

  test "STRAT-11 removing when there is no correction writes no audit" do
    Strategy::Correction.remove!(@deck, actor: @admin)

    assert_equal [], audit_rows
  end

  test "STRAT-32 a user deck correction is written on the deck and audited by deck ID; a deck not classified yet is refused" do
    user_deck = Deck.create!(user: @admin, name: "Bleeder")
    user_deck.replace_lines!(bleed_deck_quantities)

    Strategy::Correction.set!(user_deck, "wall", actor: @admin)

    deck = Deck.find(user_deck.id)
    assert_equal [ strategy("wall"), strategy("bleed"), true ], [ deck.effective_strategy, deck.auto_strategy, deck.strategy_corrected? ]
    assert_equal [ [ @admin.id, nil, user_deck.id, "create", "bleed", "bleed", "wall" ] ], audit_rows
    assert_equal 0, Twda::StrategyCorrection.count

    deck.update_columns(strategy_state: "pending")
    error = assert_raises(Strategy::Correction::IneligibleDeck) { Strategy::Correction.remove!(deck, actor: @admin) }
    assert_equal [], error.problems
    assert_equal [ true, strategy("wall").id, 1 ], [ Deck.find(deck.id)[:strategy_corrected], Deck.find(deck.id).corrected_strategy_id, audit_rows.size ]
  end
end
