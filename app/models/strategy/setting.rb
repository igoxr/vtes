class Strategy
  # The single row (id = 1) of global classification parameters.
  class Setting < ApplicationRecord
    AUDITED = %w[min_coverage toolbox_margin].freeze

    validates :min_coverage, :toolbox_margin, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }, on: :admin

    def self.current = find_by(id: 1)

    # The flat values the configuration audit compares.
    def audit_snapshot = attributes.slice(*AUDITED)
  end
end
