# The user's single in-flight collection import: a pending preview of a
# classified CSV, or the report of the last applied one (COL-12, COL-13).
class CollectionImport < ApplicationRecord
  ROW_VALUES = %i[set_abbrev card_name quantity condition language card_id].freeze
  REPORT_HEADERS = %w[line set_abbrev card_name quantity condition language card_id errors].freeze
  FORMULA_START = /\A[=+\-@\t\r]/

  belongs_to :user
  has_many :rows, -> { order(:line) }, class_name: "CollectionImportRow", dependent: :delete_all

  enum :status, { pending: "pending", applied: "applied" }

  # Replaces the user's previous import (pending or applied) with the rows of a
  # successful Collection::CsvImport result. The collection is not touched.
  def self.stage!(user, result, filename:)
    transaction do
      user.lock!
      where(user:).destroy_all
      import = create!(user:, status: :pending, filename:, warnings_text: result.warnings.map(&:value).join("\n"))
      if result.rows.any?
        CollectionImportRow.insert_all!(result.rows.map do |row|
          row.to_h.slice(:line, :printing_id, *ROW_VALUES).merge(collection_import_id: import.id, error_keys: row.errors.join(" "))
        end)
      end
      import
    end
  end

  def valid_rows = rows.where(error_keys: "")
  def rejected_rows = rows.where.not(error_keys: "")

  # Replaces the user's collection with the valid rows, summing rows of one key
  # (COL-13, COL-10). The user row lock serializes confirms; a status re-read
  # under the lock makes a second confirm a no-op. A valid row whose printing
  # was removed by a catalog import (FK nullified) aborts as :stale.
  def apply!
    transaction do
      user.lock!
      reload
      next :already_applied unless pending?

      valid = valid_rows.to_a
      next :stale if valid.any? { |row| row.printing_id.nil? }

      user.collection_items.delete_all
      items = valid.group_by { |row| [ row.printing_id, row.condition.downcase, row.language.downcase ] }.map do |(printing_id, condition, language), group|
        { user_id:, printing_id:, condition:, language:, quantity: group.sum { |row| row.quantity.to_i } }
      end
      CollectionItem.insert_all!(items) if items.any?
      applied!
      :applied
    end
  end

  # The report echoes the user's raw cells, so one that a spreadsheet would read
  # as a formula gets a leading apostrophe (CSV injection); Collection::CsvImport
  # drops that apostrophe again, keeping the report re-uploadable.
  def rejected_csv
    CSV.generate(+"", quote_empty: false) do |csv|
      csv << REPORT_HEADERS
      rejected_rows.each { |row| csv << [ row.line, *ROW_VALUES.map { |column| neutralize(row[column]) }, row.error_keys ] }
    end
  end

  private
    def neutralize(value) = value.is_a?(String) && value.match?(FORMULA_START) ? "'#{value}" : value
end
