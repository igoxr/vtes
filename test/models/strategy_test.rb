require "test_helper"

class StrategyTest < ActiveSupport::TestCase
  setup do
    reset_strategy_config!
    @admin = users(:one)
  end

  def score_strategy(**attributes)
    Strategy.new(key: "stealth", name: "Stealth", kind: "score", min_points: 5, ratio_threshold: "0.3", tie_break_position: 9, **attributes)
  end

  def errors_on(record, attribute)
    record.valid?(:admin)
    record.errors.details[attribute].map { _1[:error] }
  end

  test "STRAT-26 STRAT-23 a valid score strategy with a signal saves in the admin context" do
    strategy = score_strategy
    strategy.signals.build(source: "text", pattern: "stealth", weight: 2)

    assert strategy.save(context: :admin)
    assert_equal [ [ "text", "stealth", 2 ] ], strategy.reload.signals.pluck(:source, :pattern, :weight)
  end

  test "STRAT-26 the key none is reserved for Sem estratégia definida, and keys follow the database format" do
    assert_includes errors_on(score_strategy(key: Strategy::Correction::NONE), :key), :exclusion
    assert_includes errors_on(score_strategy(key: "Bad-Key"), :key), :invalid
    assert_includes errors_on(score_strategy(key: "1bleed"), :key), :invalid
    assert_includes errors_on(score_strategy(key: ""), :key), :blank
  end

  test "STRAT-26 names and keys are unique, and the strategy kind is supported" do
    assert_includes errors_on(score_strategy(key: "bleed"), :key), :taken
    assert_includes errors_on(score_strategy(name: "Bleed"), :name), :taken
    assert_includes errors_on(score_strategy(name: ""), :name), :blank
    assert_includes errors_on(score_strategy(kind: "magic"), :kind), :inclusion
    assert_includes errors_on(Strategy.new(key: "toolbox2", name: "Toolbox 2", kind: "toolbox"), :kind), :taken
  end

  test "STRAT-26 a score strategy needs a nonnegative integer minimum, a ratio within 0..1 and a free tie-break position" do
    assert_includes errors_on(score_strategy(min_points: -1), :min_points), :greater_than_or_equal_to
    assert_includes errors_on(score_strategy(min_points: "2.5"), :min_points), :not_an_integer
    assert_includes errors_on(score_strategy(min_points: nil), :min_points), :not_a_number
    assert_includes errors_on(score_strategy(ratio_threshold: "1.5"), :ratio_threshold), :less_than_or_equal_to
    assert_includes errors_on(score_strategy(ratio_threshold: "-0.1"), :ratio_threshold), :greater_than_or_equal_to
    assert_includes errors_on(score_strategy(tie_break_position: strategy("vote").tie_break_position), :tie_break_position), :taken
    assert_includes errors_on(score_strategy(tie_break_position: nil), :tie_break_position), :not_a_number
  end

  test "STRAT-26 a toolbox or combo strategy carries no score parameters" do
    record = Strategy.new(key: "combo2", name: "Combo 2", kind: "combo", min_points: 1)
    assert_includes errors_on(record, :min_points), :present
  end

  test "STRAT-26 key and kind cannot change after creation" do
    bleed = strategy("bleed")
    bleed.key = "bleeding"
    bleed.kind = "toolbox"
    assert_includes errors_on(bleed, :key), :immutable
    assert_includes errors_on(bleed, :kind), :immutable
  end

  test "STRAT-26 signal weights are nonnegative integers and the regex must compile" do
    signal = strategy("bleed").signals.build(source: "text", pattern: "bleed(", weight: -1)
    assert_includes errors_on(signal, :pattern), :regex_invalid
    assert_includes errors_on(signal, :weight), :greater_than_or_equal_to
    signal.weight = "1.5"
    assert_includes errors_on(signal, :weight), :not_an_integer
  end

  test "STRAT-26 a regex that passes the classifier timeout over the catalog texts is refused and nothing is saved" do
    Card.create!(id: 900_101, kind: "library", name: "Slow", card_type: "Action", text: "#{"a" * 40}!")
    bleed = strategy("bleed")

    bleed.assign_attributes(signals_attributes: [ { source: "text", pattern: "(?=(a+)+$)x", weight: 1 } ])
    assert_no_difference -> { Strategy::Signal.count } do
      assert_not bleed.save(context: :admin)
    end
    assert_equal [ :regex_timeout ], bleed.signals.last.errors.details[:pattern].map { _1[:error] }
  end

  test "STRAT-26 a type signal is a plain substring and is not compiled as a regex" do
    signal = strategy("vote").signals.build(source: "type", pattern: "action (", weight: 1)
    assert_empty errors_on(signal, :pattern)
  end

  test "STRAT-26 the settings keep coverage and Toolbox margin within 0..1" do
    setting = Strategy::Setting.current
    setting.min_coverage = "1.1"
    setting.toolbox_margin = "-0.5"
    assert_includes errors_on(setting, :min_coverage), :less_than_or_equal_to
    assert_includes errors_on(setting, :toolbox_margin), :greater_than_or_equal_to
  end

  test "STRAT-26 an audited save appends actor, operation and each field's before and after values" do
    bleed = strategy("bleed")
    signal = bleed.signals.first
    bleed.assign_attributes(ratio_threshold: "0.25", signals_attributes: [ { id: signal.id, pattern: "bleed|steal" } ])

    assert Strategy::ConfigAudit.record!(bleed, actor: @admin) { bleed.save(context: :admin) }
    audit = Strategy::ConfigAudit.recent.first
    assert_equal [ @admin.id, "Strategy", bleed.id, "update" ], [ audit.actor_id, audit.subject_type, audit.subject_id, audit.operation ]
    assert_in_delta Time.current, audit.created_at, 5
    assert_equal [ [ "ratio_threshold", "0.2", "0.25" ], [ "signals.#{signal.id}.pattern", "bleed", "bleed|steal" ] ],
                 audit.field_changes.order(:field).pluck(:field, :before_value, :after_value)
  end

  test "STRAT-26 deactivating is audited as deactivate and an invalid save writes no audit" do
    rush = strategy("rush")
    rush.active = false
    assert Strategy::ConfigAudit.record!(rush, actor: @admin) { rush.save(context: :admin) }
    assert_equal [ "deactivate", [ [ "active", "true", "false" ] ] ],
                 [ Strategy::ConfigAudit.recent.first.operation, Strategy::ConfigAudit.recent.first.field_changes.pluck(:field, :before_value, :after_value) ]

    rush.name = ""
    assert_no_difference -> { Strategy::ConfigAudit.count } do
      assert_not Strategy::ConfigAudit.record!(rush, actor: @admin) { rush.save(context: :admin) }
    end
  end
end
