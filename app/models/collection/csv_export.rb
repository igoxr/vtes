module Collection
  # Builds the user's collection as CSV (COL-09). `card_id` is always filled so
  # homonyms in one set round-trip (D1:B); empty condition and language export
  # as empty fields.
  class CsvExport
    HEADERS = %w[set_abbrev card_name quantity condition language card_id].freeze

    def initialize(user)
      @user = user
    end

    def to_csv
      CSV.generate(+"", quote_empty: false) do |csv|
        csv << HEADERS
        @user.collection_items.listing.each do |item|
          printing = item.printing
          csv << [ printing.card_set.abbrev, printing.card.name, item.quantity, item.condition, item.language, printing.card_id ]
        end
      end
    end
  end
end
