class Strategy
  # One scoring signal: a case-insensitive regex over the card text (`text`) or
  # a case-insensitive substring of the card type (`type`), worth `weight`
  # points per matching library copy (STRAT-01).
  class Signal < ApplicationRecord
    SOURCES = %w[text type].freeze
    AUDITED = %w[source pattern weight].freeze

    belongs_to :strategy, inverse_of: :signals

    validates :source, inclusion: { in: SOURCES }
    validates :pattern, presence: true
    validates :weight, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: INTEGERS.max }
    validate :pattern_completes_over_catalog, on: :admin, if: -> { source == "text" && pattern.present? }

    private
      # STRAT-26 (R6): the regex compiles as the classifier compiles it and runs
      # over every card text of the catalog within the classifier's timeout, so a
      # saved signal never fails an import. A type signal is a plain substring.
      def pattern_completes_over_catalog
        regexp = Regexp.new(pattern, Regexp::IGNORECASE, timeout: Config::REGEX_TIMEOUT)
        Card.pluck(:text).each { regexp.match?(_1) }
      rescue Regexp::TimeoutError
        errors.add(:pattern, :regex_timeout)
      rescue RegexpError
        errors.add(:pattern, :regex_invalid)
      end
  end
end
