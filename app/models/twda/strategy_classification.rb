module Twda
  # Applies the strategy classifier to TWDA decks with a config and catalog
  # facts loaded once for the whole operation.
  class StrategyClassification
    # The admin's deck-by-deck action (STRAT-29): under the importer's lock, it
    # recomputes the automatic value from the current config and catalog. While
    # an import holds the lock it writes nothing and returns :import_in_progress.
    def self.reclassify!(deck)
      Deck.transaction(requires_new: true) do
        next :import_in_progress unless Deck.connection.select_value("SELECT pg_try_advisory_xact_lock(#{Catalog::Importer::LOCK_KEY})")

        lines = deck.deck_cards.reorder(nil).pluck(:card_id, :kind, :count).map { |card_id, kind, count| { card_id:, kind:, count: } }
        facts = Strategy::CardFacts.load(lines.filter_map { _1[:card_id] })
        deck.update_columns(auto_strategy_id: new(config: Strategy::Config.load, facts:, banlist: Banlist.current!).call(lines:, event_date: deck.event.date))
        :ok
      end
    end

    # Every TWDA deck after a new banlist (FMT-27), inside the caller's
    # transaction and lock. Returns the signals that timed out; such a deck
    # keeps its strategy.
    def self.reclassify_all!
      facts = Strategy::CardFacts.load(Twda::DeckCard.where.not(card_id: nil).distinct.pluck(:card_id))
      classification = new(config: Strategy::Config.load, facts:, banlist: Banlist.current!)
      timed_out = []
      Twda::Deck.includes(:event, :deck_cards).find_each do |deck|
        lines = deck.deck_cards.map { { card_id: _1.card_id, kind: _1.kind, count: _1.count } }
        deck.update_columns(auto_strategy_id: classification.call(lines:, event_date: deck.event.date))
      rescue Strategy::SignalTimeout => timeout
        timed_out << timeout.signal_name
      end
      timed_out.uniq
    end

    def initialize(config:, facts:, banlist:)
      @banlist = banlist
      @config = config
      @classifier = Strategy::Classifier.new(config)
      @facts = facts
    end

    # The same operation with one signal left out (SRC-23).
    def without(matcher) = self.class.new(config: @config.without(matcher), facts: @facts, banlist: @banlist)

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
      lines.any? { @banlist.banned_in?(_1[:card_id], event_date.year) }
    end
  end
end
