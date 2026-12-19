module Twda
  # Applies the strategy classifier to TWDA decks with a config and catalog
  # facts loaded once for the whole operation.
  class StrategyClassification
    def initialize(config:, facts:)
      @classifier = Strategy::Classifier.new(config)
      @facts = facts
    end

    # `lines` as the importer resolves them: [{ card_id:, kind:, count: }].
    # Returns the automatic strategy ID, or nil. A card banned in a year before
    # the event's excludes the deck before Combo and points (STRAT-33).
    def call(lines:, event_date:)
      return if banned_at?(lines, event_date)

      evidence = Strategy::Evidence.new(lines: lines.map { [ _1[:card_id], _1[:kind], _1[:count] ] }, facts: @facts)
      @classifier.call(evidence)&.id
    end

    private

    def banned_at?(lines, event_date)
      lines.any? do |line|
        banned = @facts[line[:card_id]]&.banned
        banned.present? && banned.to_i < event_date.year
      end
    end
  end
end
