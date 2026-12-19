require "test_helper"

class Strategy::SeedTest < ActiveSupport::TestCase
  setup { reset_strategy_config! }

  test "STRAT-03 the seed installs the tie-break order Vote, Bleed, Wall, Rush and an active Toolbox with margin 0.25" do
    assert_equal %w[vote bleed wall rush], Strategy.score.order(:tie_break_position).pluck(:key)
    assert_equal [ 1, 2, 3, 4 ], Strategy.score.order(:tie_break_position).pluck(:tie_break_position)
    toolbox = strategy("toolbox")
    assert_equal [ "Toolbox", "toolbox", true ], [ toolbox.name, toolbox.kind, toolbox.active ]
    assert_equal BigDecimal("0.25"), Strategy::Setting.current.toolbox_margin
  end

  test "STRAT-01 the seed installs the approved signals, weights, thresholds and coverage" do
    signals = Strategy.score.order(:tie_break_position).to_h do |strategy|
      [ strategy.key, strategy.signals.order(:id).map { [ _1.source, _1.pattern, _1.weight ] } ]
    end

    assert_equal({ "vote" => [ [ "type", "political action", 1 ], [ "text", "referendum", 1 ] ],
                   "bleed" => [ [ "text", "bleed", 1 ] ],
                   "wall" => [ [ "text", "intercept", 1 ], [ "type", "reaction", 1 ] ],
                   "rush" => [ [ "type", "combat", 1 ], [ "text", "enter combat|rush", 1 ] ] }, signals)
    assert_equal [ [ 10, BigDecimal("0.2") ] ], Strategy.score.distinct.pluck(:min_points, :ratio_threshold)
    assert_equal BigDecimal("0.9"), Strategy::Setting.current.min_coverage
    assert_equal %w[Bleed Combo Rush Toolbox Vote Wall], Strategy.order(:name).pluck(:name)
    assert_equal "combo", strategy("combo").kind
  end

  test "STRAT-15 running the seed again creates nothing and never updates an existing strategy or its children" do
    counts = -> { [ Strategy, Strategy::Signal, Strategy::Setting, Strategy::ComboSignature, Strategy::SignatureCard, Strategy::CryptRequirement ].map(&:count) }
    before = counts.call
    strategy("bleed").update!(name: "Bleed (edited)", min_points: 7)
    strategy("bleed").signals.first.update!(pattern: "steal")
    strategy("vote").signals.first.destroy!
    strategy("wall").update!(active: false)
    Strategy::Setting.current.update!(min_coverage: BigDecimal("0.5"))

    Strategy::Seed.call

    assert_equal [ before[0], before[1] - 1, *before[2..] ], counts.call
    assert_equal [ "Bleed (edited)", 7, [ "steal" ] ], [ strategy("bleed").name, strategy("bleed").min_points, strategy("bleed").signals.pluck(:pattern) ]
    assert_equal [ "referendum" ], strategy("vote").signals.pluck(:pattern)
    assert_not strategy("wall").active
    assert_equal BigDecimal("0.5"), Strategy::Setting.current.min_coverage
  end

  test "STRAT-15 a missing strategy key is created with its children while existing ones stay" do
    rush = strategy("rush")
    rush.signals.delete_all
    Twda::Deck.where(auto_strategy_id: rush.id).update_all(auto_strategy_id: nil)
    rush.delete

    Strategy::Seed.call

    assert_equal [ [ "type", "combat", 1 ], [ "text", "enter combat|rush", 1 ] ], strategy("rush").signals.order(:id).map { [ _1.source, _1.pattern, _1.weight ] }
    assert_equal 6, Strategy.count
  end
end
