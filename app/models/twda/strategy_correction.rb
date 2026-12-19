module Twda
  # An admin's correction of a TWDA deck's strategy, keyed by the external ID
  # so it outlives the deck leaving the source (STRAT-09, STRAT-12). A nil
  # strategy is an explicit "Sem estratégia definida". Written only by
  # Strategy::Correction.
  class StrategyCorrection < ApplicationRecord
    belongs_to :strategy, class_name: "::Strategy", optional: true
  end
end
