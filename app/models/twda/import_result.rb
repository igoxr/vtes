module Twda
  # Same contract as the catalog result. Only the printed unresolved-card
  # warnings are capped; `warnings` keeps every one (TWDA-07).
  class ImportResult < Catalog::ImportResult
    UNRESOLVED_KEYS = %i[card_missing kind_mismatch].freeze
    MAX_UNRESOLVED_LINES = 50

    # Every line, uncapped: the record of a run must not drop the unresolved-card
    # warnings that `messages` truncates for the terminal.
    def full_messages
      [ summary_line ] + error_lines + warnings.map { |problem| warning_line(problem) }
    end

    private

    def i18n_scope = "twda.import"

    def warning_lines
      printed = 0
      lines = warnings.filter_map do |problem|
        next warning_line(problem) unless UNRESOLVED_KEYS.include?(problem.key)

        printed += 1
        warning_line(problem) if printed <= MAX_UNRESOLVED_LINES
      end
      omitted = printed - MAX_UNRESOLVED_LINES
      lines << warning_line(ImportError.new(key: :more_unresolved, count: omitted)) if omitted.positive?
      lines
    end
  end
end
