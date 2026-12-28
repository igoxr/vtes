require "test_helper"

class Deck::SimulationSettingsTest < ActiveSupport::TestCase
  def read(env)
    log = StringIO.new
    [ Deck::SimulationSettings.from_env(env, logger: Logger.new(log)).to_h.values, log.string ]
  end

  test "SIM-20 uses the defaults when nothing is set, without warning" do
    assert_equal [ [ 10_000, 1_000, 100_000, 2, 200, 200, 4 ], "" ], read({})
  end

  test "SIM-20 uses each variable in place of its default" do
    values, log = read("DECK_SIM_SAMPLES_DEFAULT" => "500", "DECK_SIM_SAMPLES_MIN" => "100",
                       "DECK_SIM_SAMPLES_MAX" => "900", "DECK_SIM_TOLERANCE_POINTS" => "5")

    assert_equal [ 500, 100, 900, 5, 200, 200, 4 ], values
    assert_empty log
  end

  test "SIM-21 falls back to the default and logs a value that is not a positive integer" do
    %w[0 -1 abc 1.5 10k].each do |bad|
      values, log = read("DECK_SIM_TOLERANCE_POINTS" => bad)

      assert_equal 2, values[3], bad
      assert_match "DECK_SIM_TOLERANCE_POINTS", log
    end
  end

  test "SIM-22 uses the three sample defaults when minimum <= default <= maximum does not hold" do
    [ { "DECK_SIM_SAMPLES_MIN" => "20000" }, { "DECK_SIM_SAMPLES_MAX" => "5000" }, { "DECK_SIM_SAMPLES_DEFAULT" => "1" } ].each do |env|
      values, log = read(env.merge("DECK_SIM_TOLERANCE_POINTS" => "3"))

      assert_equal [ 10_000, 1_000, 100_000, 3, 200, 200, 4 ], values, env.inspect
      assert_match "DECK_SIM_SAMPLES_MIN", log
    end
  end
  test "SIM-26 reads the section maximum and falls back with a warning" do
    assert_equal 300, read("DECK_SIM_MAX_SECTION_CARDS" => "300").first[4]

    values, log = read("DECK_SIM_MAX_SECTION_CARDS" => "0")
    assert_equal 200, values[4]
    assert_match "DECK_SIM_MAX_SECTION_CARDS", log
  end

  test "SIM-27 reads the distinct cards maximum and falls back with a warning" do
    assert_equal 90, read("DECK_SIM_MAX_DISTINCT_CARDS" => "90").first[5]

    values, log = read("DECK_SIM_MAX_DISTINCT_CARDS" => "many")
    assert_equal 200, values[5]
    assert_match "DECK_SIM_MAX_DISTINCT_CARDS", log
  end

  test "SIM-28 reads the crypt minimum and refuses one under the 4-card draw" do
    assert_equal 12, read("DECK_SIM_CRYPT_MIN_CARDS" => "12").first[6]

    %w[3 0 x].each do |bad|
      values, log = read("DECK_SIM_CRYPT_MIN_CARDS" => bad)
      assert_equal 4, values[6], bad
      assert_match "DECK_SIM_CRYPT_MIN_CARDS", log
    end
  end

  test "SIM-30 the deploy configuration passes every simulator variable" do
    render = -> { YAML.safe_load(ERB.new(Rails.root.join("config/deploy.yml").read).result).dig("env", "clear") }
    names = Deck::SimulationSettings::DEFAULTS.keys

    assert_equal [], names - render.().keys

    previous = ENV["DECK_SIM_SAMPLES_MAX"]
    begin
      ENV["DECK_SIM_SAMPLES_MAX"] = "5000"
      assert_equal "5000", render.().fetch("DECK_SIM_SAMPLES_MAX")
    ensure
      ENV["DECK_SIM_SAMPLES_MAX"] = previous
    end
  end
end
