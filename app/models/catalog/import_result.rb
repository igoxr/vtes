module Catalog
  # Operational outcome of one import: counts on success, errors otherwise.
  ImportResult = Data.define(:success, :counts, :errors, :warnings) do
    def self.failure(errors, warnings = [])
      new(success: false, counts: {}, errors:, warnings:)
    end

    def success? = success
  end
end
