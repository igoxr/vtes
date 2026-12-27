module Catalog
  # Operational outcome of one import: counts on success, errors otherwise.
  ImportResult = Data.define(:success, :counts, :errors, :warnings) do
    def self.failure(errors, warnings = [])
      new(success: false, counts: {}, errors:, warnings:)
    end

    def success? = success

    # Operator-facing lines in pt-BR: summary, then errors, then warnings.
    def messages
      [ summary_line ] + error_lines + warning_lines
    end

    # Every line, uncapped: what the record of a run stores.
    def full_messages
      [ summary_line ] + error_lines + warnings.map { |problem| warning_line(problem) }
    end

    private

    def i18n_scope = "catalog.import"

    def summary_line
      success? ? I18n.t("#{i18n_scope}.success", **counts) : I18n.t("#{i18n_scope}.failure")
    end

    def error_lines
      errors.map { |problem| I18n.t("#{i18n_scope}.error", message: describe(problem)) }
    end

    def warning_lines
      warnings.map { |problem| warning_line(problem) }
    end

    def warning_line(problem)
      I18n.t("#{i18n_scope}.warning", message: describe(problem))
    end

    def describe(problem)
      I18n.t("#{i18n_scope}.problems.#{problem.key}", **problem.to_h.except(:key))
    end
  end
end
