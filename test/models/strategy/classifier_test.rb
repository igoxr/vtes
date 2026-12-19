require "test_helper"

class Strategy::ClassifierTest < ActiveSupport::TestCase
  Fact = Strategy::CardFacts::Fact

  setup { reset_strategy_config! }

  # Library cards that each score one point per copy for one seeded strategy.
  FACTS = {
    1 => Fact.new(id: 1, kind: "library", card_type: "Action", text: "+1 bleed.", banned: nil, clans: [], disciplines: [], titles: []),
    2 => Fact.new(id: 2, kind: "library", card_type: "Political Action", text: "", banned: nil, clans: [], disciplines: [], titles: []),
    3 => Fact.new(id: 3, kind: "library", card_type: "Reaction", text: "", banned: nil, clans: [], disciplines: [], titles: []),
    4 => Fact.new(id: 4, kind: "library", card_type: "Combat", text: "", banned: nil, clans: [], disciplines: [], titles: []),
    9 => Fact.new(id: 9, kind: "library", card_type: "Master", text: "", banned: nil, clans: [], disciplines: [], titles: [])
  }.freeze
  CARD_IDS = { bleed: 1, vote: 2, wall: 3, rush: 4, filler: 9 }.freeze

  def classify(**copies)
    lines = copies.map { |name, count| [ CARD_IDS.fetch(name), "library", count ] }
    Strategy::Classifier.new(Strategy::Config.load).call(Strategy::Evidence.new(lines:, facts: FACTS))
  end

  test "STRAT-03 the strategy with the most points wins" do
    assert_equal strategy("bleed"), classify(bleed: 20, vote: 12, filler: 18)
    assert_equal strategy("rush"), classify(rush: 25, wall: 11, filler: 14)
  end

  test "STRAT-03 an exact tie follows the configured order Vote, Bleed, Wall, Rush" do
    assert_equal strategy("vote"), classify(bleed: 15, vote: 15, filler: 20)
    assert_equal strategy("bleed"), classify(bleed: 12, wall: 12, rush: 12, filler: 14)
    assert_equal strategy("wall"), classify(wall: 12, rush: 12, filler: 26)
  end

  test "STRAT-03 a leader within 1.25x of a qualified runner-up is Toolbox, just above it is the leader" do
    assert_equal strategy("toolbox"), classify(bleed: 15, vote: 12, filler: 23)
    assert_equal strategy("bleed"), classify(bleed: 16, vote: 12, filler: 22)
  end

  test "STRAT-03 a runner-up that did not qualify is never the second best" do
    # Vote has 13 points, over the minimum but under 0.20 x 70 = 14; within the margin it would make Toolbox.
    assert_equal strategy("bleed"), classify(bleed: 15, vote: 13, filler: 42)
  end

  test "STRAT-03 an inactive Toolbox leaves the leader" do
    strategy("toolbox").update!(active: false)

    assert_equal strategy("bleed"), classify(bleed: 15, vote: 12, filler: 23)
  end

  test "STRAT-03 the Toolbox margin comes from the settings" do
    Strategy::Setting.current.update!(toolbox_margin: 0)
    assert_equal strategy("bleed"), classify(bleed: 15, vote: 12, filler: 23)

    Strategy::Setting.current.update!(toolbox_margin: 1)
    assert_equal strategy("toolbox"), classify(bleed: 24, vote: 12, filler: 14)
  end

  test "STRAT-03 the tie-break order comes from the configuration" do
    strategy("vote").update!(tie_break_position: 9)

    assert_equal strategy("bleed"), classify(bleed: 15, vote: 15, filler: 20)
  end
end
