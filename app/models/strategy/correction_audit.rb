class Strategy
  # One appended record per correction created, changed or removed (STRAT-11).
  # Values are strategy keys; nil is "Sem estratégia definida".
  class CorrectionAudit < ApplicationRecord
    ACTIONS = %w[create update remove].freeze

    scope :for_twda, ->(external_id) { where(twda_external_id: external_id).order(created_at: :desc, id: :desc) }
  end
end
