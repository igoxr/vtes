module Twda
  # Applies the strategy classifier to TWDA decks with a config and catalog
  # facts loaded once for the whole operation.
  class StrategyClassification
    def initialize(config:, facts:)
      @classifier = Strategy::Classifier.new(config)
      @facts = facts
    end

    # `lines` as the importer resolves them: [{ card_id:, kind:, count: }].
    # Returns the automatic strategy ID, or nil.
    def call(lines:)
      evidence = Strategy::Evidence.new(lines: lines.map { [ _1[:card_id], _1[:kind], _1[:count] ] }, facts: @facts)
      @classifier.call(evidence)&.id
    end
  end
end
