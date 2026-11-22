module Collection
  # Validates an uploaded collection CSV and classifies its rows without
  # writing anything (COL-07, COL-08, COL-10, COL-12). A structural problem or
  # an exceeded limit rejects the whole file; otherwise every data row comes
  # back with its physical line, stripped values, resolved printing and errors.
  class CsvImport
    HEADERS = %w[set_abbrev card_name quantity condition language].freeze
    OPTIONAL_HEADERS = %w[card_id].freeze
    MAX_BYTES = 5.megabytes
    MAX_ROWS = 10_000
    FILE_NAME = "collection.csv".freeze
    DIGITS = /\A\d+\z/
    # The apostrophe CollectionImport#rejected_csv puts before a formula-like cell.
    ESCAPED_FORMULA = /\A'(?=[=+\-@\t\r])/

    Result = Data.define(:errors, :warnings, :rows) do
      def success? = errors.empty?
    end

    Row = Data.define(:line, :set_abbrev, :card_name, :quantity, :condition, :language, :card_id, :printing_id, :errors) do
      def valid? = errors.empty?
    end

    def self.call(upload)
      return failure(:missing_file) if upload.nil?
      return failure(:file_too_large) if upload.size > MAX_BYTES

      table = Catalog::CsvTable.parse(FILE_NAME, upload.read, required_headers: HEADERS)
      return Result.new(errors: table.errors, warnings: [], rows: []) unless table.success?
      return failure(:too_many_rows) if table.rows.size > MAX_ROWS

      warnings = table.warnings.reject { |warning| OPTIONAL_HEADERS.include?(warning.value) }
      Result.new(errors: [], warnings:, rows: new.classify(table.rows))
    end

    def self.failure(key)
      Result.new(errors: [ Catalog::ImportError.new(key:, file: FILE_NAME) ], warnings: [], rows: [])
    end
    private_class_method :failure

    def classify(table_rows)
      drafts = table_rows.map { |row| draft(row) }
      resolved = PrintingReference.resolve(drafts.filter_map { |draft| draft[:reference] })
      drafts.each { |draft| resolve(draft, resolved) }
      reject_exceeded_totals(drafts)

      drafts.map do |draft|
        Row.new(**draft.slice(:line, :set_abbrev, :card_name, :quantity, :condition, :language, :card_id, :printing_id, :errors))
      end
    end

    private

    def draft(row)
      values = (HEADERS + OPTIONAL_HEADERS).to_h { |column| [ column.to_sym, row[column].to_s.sub(ESCAPED_FORMULA, "").strip ] }
      draft = values.merge(line: row.line, printing_id: nil, errors: field_errors(values))
      draft.merge(reference: reference(values))
    end

    def field_errors(values)
      errors = []
      errors << :quantity_invalid unless values[:quantity].match?(DIGITS) && CollectionItem::QUANTITY_RANGE.cover?(values[:quantity].to_i)
      errors << :condition_invalid unless valid_token?(values[:condition], CollectionItem::CONDITIONS)
      errors << :language_invalid unless valid_token?(values[:language], CollectionItem::LANGUAGES)
      errors << :set_abbrev_blank if values[:set_abbrev].empty?
      errors << :card_id_invalid unless values[:card_id].empty? || values[:card_id].match?(DIGITS)
      errors << :card_name_blank if values[:card_id].empty? && values[:card_name].empty?
      errors
    end

    def valid_token?(value, tokens)
      value.empty? || tokens.include?(value.downcase)
    end

    # nil when the row cannot point at a printing (blank set, malformed card id,
    # neither card id nor name), so it is never resolved to any printing.
    def reference(values)
      return if values[:set_abbrev].empty?
      return if values[:card_id].empty? ? values[:card_name].empty? : !values[:card_id].match?(DIGITS)

      card_id = values[:card_id].empty? ? nil : values[:card_id].to_i
      PrintingReference::Reference.new(set_abbrev: values[:set_abbrev], card_id:, card_name: values[:card_name])
    end

    def resolve(draft, resolved)
      return unless draft[:reference]

      case (outcome = resolved.fetch(draft[:reference]))
      when :not_found then draft[:errors] << :printing_not_found
      when :ambiguous then draft[:errors] << :printing_ambiguous
      else draft[:printing_id] = outcome.id
      end
    end

    # D2:A: valid rows of one key (printing, condition, language) are summed at
    # apply; past the maximum, every row of that key is rejected.
    def reject_exceeded_totals(drafts)
      drafts.select { |draft| draft[:errors].empty? }
            .group_by { |draft| [ draft[:printing_id], draft[:condition].downcase, draft[:language].downcase ] }
            .each_value do |group|
              next if group.sum { |draft| draft[:quantity].to_i } <= CollectionItem::QUANTITY_RANGE.max

              group.each { |draft| draft[:errors] << :quantity_total_exceeded }
            end
    end
  end
end
