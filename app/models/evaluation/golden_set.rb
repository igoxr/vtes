module Evaluation
  # The versioned questions the retrieval is measured with (EVAL-01).
  module GoldenSet
    DEFAULT_PATH = Rails.root.join("db/knowledge/golden_set.yml")

    Entry = Data.define(:id, :category, :question, :expected_sources, :expected_facts, :expected_answer_type,
                        :citation_required)

    def self.load(path = DEFAULT_PATH)
      entries = YAML.safe_load_file(path).map { Entry.new(**_1.symbolize_keys) }
      duplicated = entries.map(&:id).tally.select { _2 > 1 }.keys
      raise ArgumentError, "ids repetidos: #{duplicated.join(", ")}" if duplicated.any?

      entries
    end
  end
end
