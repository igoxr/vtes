class Strategy
  # Sets and removes a TWDA deck's strategy correction with its audit record,
  # in one transaction that first locks the deck row, so concurrent corrections
  # of the same deck never read a stale prior value (STRAT-10, STRAT-11).
  module Correction
    NONE = "none"

    class InvalidStrategy < StandardError; end

    # `key` is an active strategy's key or NONE; anything else raises
    # InvalidStrategy and writes nothing.
    def self.set!(deck, key, actor:)
      strategy = key == NONE ? nil : Strategy.active.find_by(key:)
      raise InvalidStrategy, key.to_s if strategy.nil? && key != NONE

      deck.transaction do
        prior = prior_state(deck)
        Twda::StrategyCorrection.upsert({ external_id: deck.external_id, strategy_id: strategy&.id, actor_id: actor.id },
                                        unique_by: :external_id)
        audit!(deck, actor, prior[:corrected] ? "update" : "create", prior, strategy&.key)
      end
    end

    # Restores the latest automatic value; without a correction it is a no-op.
    def self.remove!(deck, actor:)
      deck.transaction do
        prior = prior_state(deck)
        next unless prior[:corrected]

        Twda::StrategyCorrection.where(external_id: deck.external_id).delete_all
        audit!(deck, actor, "remove", prior, prior[:automatic])
      end
    end

    def self.prior_state(deck)
      deck.lock!
      correction = Twda::StrategyCorrection.includes(:strategy).find_by(external_id: deck.external_id)
      automatic = deck.auto_strategy&.key
      { corrected: correction.present?, automatic:, effective: correction ? correction.strategy&.key : automatic }
    end

    def self.audit!(deck, actor, action, prior, resulting)
      CorrectionAudit.create!(actor_id: actor.id, twda_external_id: deck.external_id, action:,
                              prior_automatic: prior[:automatic], prior_effective: prior[:effective], resulting_effective: resulting)
    end

    private_class_method :prior_state, :audit!
  end
end
