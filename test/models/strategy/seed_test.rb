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
end
