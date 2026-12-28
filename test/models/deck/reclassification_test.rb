require "test_helper"

class Deck::ReclassificationTest < ActiveSupport::TestCase
  setup do
    reset_strategy_config!
    @quantities = bleed_deck_quantities
    @deck = users(:one).decks.create!(name: "Sem formato")
    @deck.replace_lines!(@quantities)
  end

  def state(deck = @deck) = deck.reload.strategy_state

  def load_standard(**limits)
    entry = formats(:standard).rulesets.order(:version).map { _1.attributes.slice("version", *Format::RulesetLoader::LIMITS) }
    entry << entry.last.merge("version" => entry.last["version"] + 1, **limits.stringify_keys)
    Dir.mktmpdir do |dir|
      data = { "slug" => "vekn-standard", "name" => "V:EKN Standard Constructed", "default" => true,
               "versions" => entry.map { _1.merge("effective_on" => _1["effective_on"].to_s) } }
      File.write(File.join(dir, "standard.yml"), data.to_yaml)
      Format::RulesetLoader.call(dir)
    end
  end

  test "FMT-27 a new ruleset version reclassifies the decks of the format, keeping their record" do
    limited = create_limited_format
    other = users(:one).decks.create!(name: "Outro formato", deck_format: limited)
    other.replace_lines!(@quantities)
    other.update_columns(strategy_state: "pending")
    record = @deck.reload.values_at(:validated_ruleset_id, :validated_at)

    load_standard(crypt_min: 40)

    assert_equal "ineligible", state
    assert_equal "pending", state(other)
    assert_equal record, @deck.reload.values_at(:validated_ruleset_id, :validated_at)
    assert @deck.validation_outdated?
  end

  def fixture_deck
    assert import_catalog_fixture.success?
    deck = users(:one).decks.create!(name: "Do catálogo")
    deck.replace_lines!(200_001 => 12, 100_001 => 60)
    deck
  end

  # The same export with only the Banned year of one library card set.
  def banning_csv(card_id)
    csv = CSV.parse(catalog_fixture_entries.fetch("vteslib.csv").dup.force_encoding("UTF-8").delete_prefix("\uFEFF"), headers: true)
    csv.find { _1["Id"] == card_id.to_s }["Banned"] = "2020"
    { "vteslib.csv" => csv.to_csv }
  end

  test "FMT-27 a new banlist version from the catalog import reclassifies the decks" do
    deck = fixture_deck
    assert_not_equal "ineligible", state(deck)

    assert import_catalog_fixture(banning_csv(100_001)).success?

    assert_nil Card.find(100_001).retired_at
    assert_equal "ineligible", state(deck)
  end

  test "FMT-27 an import that retires a card without a new banlist reclassifies only the decks holding it" do
    holding = fixture_deck
    other = users(:one).decks.create!(name: "Sem a carta")
    other.replace_lines!(200_001 => 12, 100_002 => 60)
    [ holding, other ].each { _1.update_columns(strategy_state: "pending") }
    csv = CSV.parse(catalog_fixture_entries.fetch("vteslib.csv").dup.force_encoding("UTF-8").delete_prefix("\uFEFF"), headers: true)
    csv.delete_if { _1["Id"] == "100001" }
    version = Banlist.current.version

    with_card_drop(1.0) { assert import_catalog_fixture("vteslib.csv" => csv.to_csv).success? }

    assert_equal version, Banlist.current.version
    assert_equal "ineligible", state(holding)
    assert_equal "pending", state(other)
  end

  test "FMT-27 a signal that times out keeps that deck as it was and goes on with the others" do
    other = users(:one).decks.create!(name: "Segundo")
    other.replace_lines!(@quantities)
    [ @deck, other ].each { _1.update_columns(strategy_state: "pending") }
    stuck = @deck.id
    original = Deck::StrategyClassification.method(:new)
    failing = Object.new.tap { |object| object.define_singleton_method(:call) { raise Strategy::SignalTimeout.new(Struct.new(:name).new("bleed")) } }
    Deck::StrategyClassification.define_singleton_method(:new) { |deck| deck.id == stuck ? failing : original.call(deck) }

    begin
      assert_equal [ "bleed" ], Deck::Reclassification.call
    ensure
      Deck::StrategyClassification.singleton_class.send(:remove_method, :new)
    end

    assert_equal "pending", state
    assert_equal "classified", state(other)
  end

  private
    def with_card_drop(value)
      previous = Rails.configuration.x.sources.max_card_drop
      Rails.configuration.x.sources.max_card_drop = value
      yield
    ensure
      Rails.configuration.x.sources.max_card_drop = previous
    end
end
