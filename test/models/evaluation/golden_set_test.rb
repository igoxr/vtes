require "test_helper"

class Evaluation::GoldenSetTest < ActiveSupport::TestCase
  test "EVAL-01 the versioned golden set has every field in every entry" do
    entries = Evaluation::GoldenSet.load

    assert_operator entries.size, :>=, 55
    assert_equal %w[card conduct rules strategy tournament twda], entries.map(&:category).uniq.sort
    entries.each do |entry|
      assert entry.id.present? && entry.question.present? && entry.expected_answer_type.present?, entry.id
      assert entry.expected_sources.any? && entry.expected_facts.any?, entry.id
      assert_includes [ true, false ], entry.citation_required, entry.id
      entry.expected_sources.each { assert_match(/\A(rulebook|tournament_rules|judges_guide|card|twda|strategy_guide_pt|top_cards|top_crypt_cards|basic_concepts|noob_deckbuilding):/, _1, entry.id) }
    end
  end

  test "EVAL-01 a missing field or a repeated id is refused" do
    Tempfile.create([ "golden", ".yml" ]) do |file|
      file.write("- {id: a, category: rules, question: q}\n")
      file.flush
      assert_raises(ArgumentError) { Evaluation::GoldenSet.load(file.path) }
    end
    Tempfile.create([ "golden", ".yml" ]) do |file|
      entry = "{id: a, category: c, question: q, expected_sources: [s], expected_facts: [f], expected_answer_type: t, citation_required: true}"
      file.write("- #{entry}\n- #{entry}\n")
      file.flush
      assert_raises(ArgumentError) { Evaluation::GoldenSet.load(file.path) }
    end
  end
end
