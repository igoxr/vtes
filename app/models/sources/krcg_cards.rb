module Sources
  # Reads the KRCG vtes.json and validates what is stored from it, without
  # touching the database. Any structural error rejects the whole file.
  class KrcgCards
    MAX_BYTES = 64.megabytes
    MAX_LISTED_ERRORS = 50
    INT_MAX = 2_147_483_647
    LANGUAGES = %w[fr es].freeze

    Result = Data.define(:success, :cards, :errors, :warnings) do
      def success? = success
    end

    def self.read(path) = new(path).read

    def initialize(path)
      @path = path.to_s
      @errors = []
      @error_count = 0
    end

    # cards: [{id:, rulings: [{card_id:, group_name:, text:, references:}], translations: [{card_id:, language:, ...}]}]
    def read
      return failure(:file_not_found, file: @path) unless File.file?(@path)
      return failure(:file_too_large, value: MAX_BYTES) if File.size(@path) > MAX_BYTES

      content = File.binread(@path).force_encoding(Encoding::UTF_8)
      return failure(:invalid_encoding, file: @path) unless content.valid_encoding?

      data = JSON.parse(content)
      return failure(:not_a_card_list) unless data.is_a?(Array) && data.any?

      finish(parse(data))
    rescue JSON::ParserError => error
      failure(:invalid_json, value: error.message.lines.first.to_s.strip.truncate(200))
    end

    private

    def failure(key, **fields)
      Result.new(success: false, cards: [], errors: [ Catalog::ImportError.new(key:, **fields) ], warnings: [])
    end

    def finish(cards)
      return Result.new(success: true, cards:, errors: [], warnings: []) if @error_count.zero?

      omitted = @error_count - @errors.size
      @errors << Catalog::ImportError.new(key: :too_many_errors, value: omitted) if omitted.positive?
      Result.new(success: false, cards: [], errors: @errors, warnings: [])
    end

    def parse(data)
      seen = Set.new
      data.each_with_index.filter_map do |raw, index|
        at = "cards[#{index}]"
        next invalid(at) unless raw.is_a?(Hash)

        id = raw["id"]
        next invalid("#{at}.id") unless id.is_a?(Integer) && (1..INT_MAX).cover?(id)
        next add(:duplicate_id, card_id: id) unless seen.add?(id)

        { id:, rulings: parse_rulings(raw["rulings"], id, at), translations: parse_translations(raw["i18n"], id, at) }
      end
    end

    # The source repeats no ID per ruling; identical ones of a card count once.
    def parse_rulings(raw, card_id, at)
      return invalid("#{at}.rulings", card_id) || [] unless raw.is_a?(Array)

      raw.each_with_index.filter_map do |ruling, index|
        field = "#{at}.rulings[#{index}]"
        next invalid(field, card_id) unless ruling.is_a?(Hash) && text?(ruling["text"]) &&
                                            (ruling["group"].nil? || string?(ruling["group"])) && ruling["references"].is_a?(Array)

        references = ruling["references"].map { parse_reference(_1, card_id, field) }
        { card_id:, group_name: ruling["group"].presence, text: ruling["text"], references: }
      end.uniq
    end

    def parse_reference(raw, card_id, field)
      return invalid("#{field}.references", card_id) unless raw.is_a?(Hash) && text?(raw["label"]) && text?(raw["url"])

      { label: raw["label"], url: raw["url"] }
    end

    def parse_translations(raw, card_id, at)
      return invalid("#{at}.i18n", card_id) || [] unless raw.is_a?(Hash)

      raw.slice(*LANGUAGES).filter_map do |language, value|
        next invalid("#{at}.i18n.#{language}", card_id) unless value.is_a?(Hash) && text?(value["name"]) &&
                                                              string?(value["text"]) && (value["flavor"].nil? || string?(value["flavor"]))

        { card_id:, language:, name: value["name"], text: value["text"], flavor_text: value["flavor"].presence }
      end
    end

    # PostgreSQL cannot store a NUL character.
    def string?(value) = value.is_a?(String) && !value.include?("\0")

    def text?(value) = string?(value) && !value.empty?

    def invalid(field, card_id = nil) = add(:invalid_field, card_id:, value: field)

    # Counts every error but keeps only the first MAX_LISTED_ERRORS; returns nil.
    def add(key, **fields)
      @error_count += 1
      @errors << Catalog::ImportError.new(key:, **fields) if @errors.size < MAX_LISTED_ERRORS
      nil
    end
  end
end
