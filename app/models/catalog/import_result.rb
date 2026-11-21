module Catalog
  # Operational outcome of one import: counts on success, errors otherwise.
  ImportResult = Data.define(:success, :counts, :errors, :warnings) do
    def self.failure(errors, warnings = [])
      new(success: false, counts: {}, errors:, warnings:)
    end

    def success? = success

    # Operator-facing lines in pt-BR: summary, then errors, then warnings.
    def messages
      summary = success? ? I18n.t("catalog.import.success", **counts) : I18n.t("catalog.import.failure")
      [ summary ] +
        errors.map { |problem| I18n.t("catalog.import.error", message: describe(problem)) } +
        warnings.map { |problem| I18n.t("catalog.import.warning", message: describe(problem)) }
    end

    private

    def describe(problem)
      I18n.t("catalog.import.problems.#{problem.key}", **problem.to_h.except(:key))
    end
  end
end
