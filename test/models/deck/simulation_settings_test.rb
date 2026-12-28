require "test_helper"

class Deck::SimulationSettingsTest < ActiveSupport::TestCase
  def read(env)
    log = StringIO.new
    [ Deck::SimulationSettings.from_env(env, logger: Logger.new(log)).to_h.values, log.string ]
  end

  test "SIM-20 uses the defaults when nothing is set, without warning" do
    assert_equal [ [ 10_000, 1_000, 100_000, 2 ], "" ], read({})
  end

  test "SIM-20 uses each variable in place of its default" do
    values, log = read("DECK_SIM_SAMPLES_DEFAULT" => "500", "DECK_SIM_SAMPLES_MIN" => "100",
                       "DECK_SIM_SAMPLES_MAX" => "900", "DECK_SIM_TOLERANCE_POINTS" => "5")

    assert_equal [ 500, 100, 900, 5 ], values
    assert_empty log
  end

  test "SIM-21 falls back to the default and logs a value that is not a positive integer" do
    %w[0 -1 abc 1.5 10k].each do |bad|
      values, log = read("DECK_SIM_TOLERANCE_POINTS" => bad)

      assert_equal 2, values.last, bad
      assert_match "DECK_SIM_TOLERANCE_POINTS", log
    end
  end

  test "SIM-22 uses the three sample defaults when minimum <= default <= maximum does not hold" do
    [ { "DECK_SIM_SAMPLES_MIN" => "20000" }, { "DECK_SIM_SAMPLES_MAX" => "5000" }, { "DECK_SIM_SAMPLES_DEFAULT" => "1" } ].each do |env|
      values, log = read(env.merge("DECK_SIM_TOLERANCE_POINTS" => "3"))

      assert_equal [ 10_000, 1_000, 100_000, 3 ], values, env.inspect
      assert_match "DECK_SIM_SAMPLES_MIN", log
    end
  end
end
