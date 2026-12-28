require "test_helper"

class Deck::ValidationReferenceTest < ActiveSupport::TestCase
  REFERENCE = YAML.safe_load_file(Rails.root.join("test/fixtures/files/validation_cases.yml"))

  setup do
    @cards = REFERENCE["cards"].each_with_index.to_h do |(key, spec), index|
      attributes = spec["kind"] == "crypt" ? { card_type: "Vampire", crypt_group: spec["group"] } : { card_type: "Master" }
      retired_at = Time.current if REFERENCE["retired"].include?(key)
      [ key, Card.create!(id: 200_970 + index, kind: spec["kind"], name: "Reference #{key}", retired_at:, **attributes) ]
    end
    REFERENCE["banned"].each { ban!(@cards.fetch(_1)) }
    reset_strategy_config!
  end

  REFERENCE["cases"].each do |example|
    test "FMT-07 reference case: #{example["name"]}" do
      deck = users(:one).decks.create!(name: example["name"])
      deck.replace_lines!(example["lines"].to_h { |key, quantity| [ @cards.fetch(key).id, quantity ] })
      if example["outdated"]
        previous = formats(:standard).current_ruleset
        previous.update!(current: false)
        formats(:standard).rulesets.create!(previous.attributes.slice(*Format::RulesetLoader::LIMITS).merge(version: 2, current: true))
      end

      lines = deck.lines.to_a
      lines << Deck::TextImport::MissingLine.new(name: example["missing"], quantity: 1) if example["missing"]
      warnings = deck.reload.validation_outdated? ? [ :outdated ] : []
      result = Deck::Validation.new(lines, ruleset: deck.ruleset, banlist: Banlist.current).call(warnings:)

      assert_equal example["errors"].map(&:to_sym), result.errors.map(&:key)
      assert_equal example.fetch("warnings", []).map(&:to_sym), result.warnings
      assert_equal example["errors"].empty?, result.valid
    end
  end

  test "FMT-07 the reference set covers every kind of case the criterion names" do
    names = REFERENCE["cases"].map { _1["name"] }

    [ "minimum library", "maximum library", "minimum crypt", "banned card", "non-consecutive groups", "nonexistent card",
      "retired card", "outdated ruleset", "valid deck" ].each { assert_includes names, _1 }
  end
end
