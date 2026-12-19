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

  def signature(name)
    record = strategy("combo").combo_signatures.find_by!(name:)
    groups = record.signature_cards.order(:alternative_group, :card_id).group_by(&:alternative_group)
                   .transform_values { |cards| cards.to_h { [ _1.card_id, _1.min_quantity ] } }
    [ record.active, groups, record.crypt_requirements.order(:id).map { [ _1.kind, _1.value ] } ]
  end

  test "STRAT-16 the Chameleon signature is persisted with its card, quantity and Baron condition" do
    assert_equal [ true, { 1 => { 100320 => 1 } }, [ [ "title", "baron" ] ] ], signature("Chameleon")
  end

  test "STRAT-17 the Baltimore Purge signature is persisted with any resolved crypt card" do
    assert_equal [ true, { 1 => { 100128 => 1 } }, [ [ "any", nil ] ] ], signature("Baltimore Purge")
  end

  test "STRAT-18 the Nergal Beast signature is persisted with both Nergal crypt IDs" do
    assert_equal [ true, { 1 => { 100280 => 1 } }, [ [ "card", "201048" ], [ "card", "201049" ] ] ], signature("Nergal Beast")
  end

  test "STRAT-19 the Cybelotron signature is persisted with four cards, the 13 Masters as alternatives and Cybele" do
    masters = [ 100114, 100312, 100342, 100521, 100572, 100774, 101267, 101312, 101424, 101498, 101534, 102116, 102277 ]

    assert_equal [ true, { 1 => { 100280 => 1 }, 2 => { 101143 => 1 }, 3 => { 101832 => 1 }, 4 => { 102044 => 1 },
                           5 => masters.index_with(1) }, [ [ "card", "200305" ] ] ], signature("Cybelotron")
  end

  test "STRAT-20 the Madness Reversal signature is persisted with both clans" do
    assert_equal [ true, { 1 => { 101139 => 1 }, 2 => { 101629 => 1 } }, [ [ "clan", "Malkavian" ], [ "clan", "Malkavian antitribu" ] ] ],
                 signature("Madness Reversal")
  end

  test "STRAT-21 the Spirit Marionette signature is persisted with Heidelberg Castle and Dominate or Obeah" do
    assert_equal [ true, { 1 => { 101848 => 1 }, 2 => { 100908 => 1 } }, [ [ "discipline", "dom" ], [ "discipline", "obe" ] ] ],
                 signature("Spirit Marionette + Heidelberg Castle")
  end

  test "STRAT-15 the six signatures are seeded in order under the Combo strategy and stay editable rows" do
    names = [ "Chameleon", "Baltimore Purge", "Nergal Beast", "Cybelotron", "Madness Reversal", "Spirit Marionette + Heidelberg Castle" ]
    assert_equal names, strategy("combo").combo_signatures.order(:position).pluck(:name)
    assert_equal [ 1, 2, 3, 4, 5, 6 ], strategy("combo").combo_signatures.order(:position).pluck(:position)

    strategy("combo").combo_signatures.find_by!(name: "Chameleon").signature_cards.first.update!(min_quantity: 2)
    Strategy::Seed.call
    assert_equal 2, strategy("combo").combo_signatures.find_by!(name: "Chameleon").signature_cards.first.min_quantity
    assert_equal 6, Strategy::ComboSignature.count
  end
end
