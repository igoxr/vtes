class Strategy
  # One scoring signal: a case-insensitive regex over the card text (`text`) or
  # a case-insensitive substring of the card type (`type`), worth `weight`
  # points per matching library copy (STRAT-01).
  class Signal < ApplicationRecord
    SOURCES = %w[text type].freeze

    belongs_to :strategy, inverse_of: :signals

    validates :source, inclusion: { in: SOURCES }
    validates :pattern, presence: true
    validates :weight, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  end
end
