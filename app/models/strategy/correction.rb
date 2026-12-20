class Strategy
  # Sets and removes a deck's strategy correction with its audit record, in one
  # transaction that first locks the deck row, so concurrent corrections of the
  # same deck never read a stale prior value. A TWDA deck's correction lives in
  # twda_strategy_corrections (STRAT-10, STRAT-11); a user deck's in its own
  # columns, and only while the deck is eligible (STRAT-32).
  module Correction
    NONE = "none"

    class InvalidStrategy < StandardError; end

    # A user deck that is not eligible, or not classified yet; nothing is written.
    class IneligibleDeck < StandardError
      attr_reader :problems

      def initialize(problems)
        @problems = problems
        super(problems.join(" "))
      end
    end

    # `key` is an active strategy's key or NONE; anything else raises
    # InvalidStrategy and writes nothing.
    def self.set!(deck, key, actor:)
      strategy = key == NONE ? nil : Strategy.active.find_by(key:)
      raise InvalidStrategy, key.to_s if strategy.nil? && key != NONE

      deck.transaction do
        prior = prior_state(deck)
        if deck.is_a?(::Deck)
          deck.update_columns(strategy_corrected: true, corrected_strategy_id: strategy&.id)
        else
          Twda::StrategyCorrection.upsert({ external_id: deck.external_id, strategy_id: strategy&.id, actor_id: actor.id },
                                          unique_by: :external_id)
        end
        audit!(deck, actor, prior[:corrected] ? "update" : "create", prior, strategy&.key)
      end
    end

    # Restores the latest automatic value; without a correction it is a no-op.
    def self.remove!(deck, actor:)
      deck.transaction do
        prior = prior_state(deck)
        next unless prior[:corrected]

        if deck.is_a?(::Deck)
          deck.update_columns(strategy_corrected: false, corrected_strategy_id: nil)
        else
          Twda::StrategyCorrection.where(external_id: deck.external_id).delete_all
        end
        audit!(deck, actor, "remove", prior, prior[:automatic])
      end
    end

    def self.prior_state(deck)
      deck.lock!
      return user_deck_prior_state(deck) if deck.is_a?(::Deck)

      correction = Twda::StrategyCorrection.includes(:strategy).find_by(external_id: deck.external_id)
      automatic = deck.auto_strategy&.key
      { corrected: correction.present?, automatic:, effective: correction ? correction.strategy&.key : automatic }
    end

    # The deck must be eligible now (the catalog may have banned a card since
    # its last classification) and classified (its category visible).
    def self.user_deck_prior_state(deck)
      classification = ::Deck::StrategyClassification.new(deck)
      raise IneligibleDeck, classification.problems unless classification.eligible? && deck.strategy_visible?

      { corrected: deck.strategy_corrected?, automatic: deck.auto_strategy&.key, effective: deck.effective_strategy&.key }
    end

    def self.audit!(deck, actor, action, prior, resulting)
      subject = deck.is_a?(::Deck) ? { deck_id: deck.id } : { twda_external_id: deck.external_id }
      CorrectionAudit.create!(actor_id: actor.id, **subject, action:,
                              prior_automatic: prior[:automatic], prior_effective: prior[:effective], resulting_effective: resulting)
    end

    private_class_method :prior_state, :user_deck_prior_state, :audit!
  end
end
