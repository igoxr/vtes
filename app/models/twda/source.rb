module Twda
  # Reads the KRCG TWDA JSON and validates it structurally, without touching the
  # database. Success carries a normalized Dataset; any structural error rejects
  # the whole file (TWDA-02), with every error accumulated (50 listed + a count).
  class Source
    MAX_BYTES = 64.megabytes
    MAX_LISTED_ERRORS = 50
    INT_MAX = 2_147_483_647
    KINDS = { "Crypt" => "crypt", "Library" => "library" }.freeze
    COUNT_RANGE = 1..999
    EVENT_FIELDS = %i[name date end_date place format url online finals players_count rounds].freeze

    Result = Data.define(:success, :dataset, :errors, :warnings) do
      def success? = success
    end
    # countries: [{code:, name:, continent:, flag:}]; events: { identity_key => attrs
    # (+ country_code) }; decks: [{external_id:, event_key:, ...}]; lines: { external_id => [..] }.
    Dataset = Data.define(:countries, :events, :decks, :lines)

    CHECKS = {
      string: ->(v) { v.is_a?(String) },
      text: ->(v) { v.is_a?(String) && !v.empty? },
      natural: ->(v) { v.is_a?(Integer) && (0..INT_MAX).cover?(v) },
      positive: ->(v) { v.is_a?(Integer) && (1..INT_MAX).cover?(v) },
      count: ->(v) { v.is_a?(Integer) && COUNT_RANGE.cover?(v) },
      number: ->(v) { (v.is_a?(Integer) || v.is_a?(Float)) && v.abs < 100_000 },
      boolean: ->(v) { v == true || v == false },
      date: ->(v) { v.is_a?(String) && v.match?(/\A\d{4}-\d{2}-\d{2}\z/) && Date.valid_date?(*v.split("-").map(&:to_i)) && v >= "0001" }
    }.freeze

    def self.read(path) = new(path).read

    def initialize(path)
      @path = path.to_s
      @errors = []
      @error_count = 0
      @warnings = []
    end

    def read
      return failure(:file_not_found, value: @path) unless File.file?(@path)
      return failure(:file_too_large, value: MAX_BYTES) if File.size(@path) > MAX_BYTES

      content = File.binread(@path).force_encoding(Encoding::UTF_8)
      return failure(:invalid_encoding) unless content.valid_encoding?

      data = JSON.parse(content)
      return failure(:not_a_deck_object) unless data.is_a?(Hash) && data.any?

      build(data)
    rescue JSON::ParserError => error
      failure(:invalid_json, value: error.message.lines.first.to_s.strip.truncate(200))
    end

    private

    def failure(key, **fields)
      Result.new(success: false, dataset: nil, errors: [ ImportError.new(key:, **fields) ], warnings: [])
    end

    def build(data)
      countries = {}
      events = {}
      decks = []
      lines = {}

      data.keys.sort.each do |key|
        parsed = parse_deck(key, data[key]) or next
        deck, event, country, deck_lines = parsed.values_at(:deck, :event, :country, :lines)
        countries[country[:code]] ||= country if country
        register_event(events, event, key)
        decks << deck.merge(event_key: event[:identity_key])
        lines[key] = deck_lines
      end

      finish(Dataset.new(countries: countries.values.sort_by { _1[:code] }, events:, decks:, lines:))
    end

    def finish(dataset)
      if @error_count.zero?
        Result.new(success: true, dataset:, errors: [], warnings: @warnings)
      else
        errors = @errors.dup
        omitted = @error_count - errors.size
        errors << ImportError.new(key: :too_many_errors, count: omitted) if omitted.positive?
        Result.new(success: false, dataset: nil, errors:, warnings: @warnings)
      end
    end

    # The first deck (by external_id) fixes the event metadata; divergence is a warning (R9).
    def register_event(events, event, deck_id)
      return unless event

      known = events[event[:identity_key]]
      return events[event[:identity_key]] = event unless known

      differing = EVENT_FIELDS.reject { blank_to_nil(known[_1]) == blank_to_nil(event[_1]) }
      @warnings << ImportError.new(key: :event_conflict, deck_id:, field: differing.join(", ")) if differing.any?
    end

    def parse_deck(key, raw)
      return add(:invalid_field, deck_id: key, field: "deck", value: show(raw)) && nil unless raw.is_a?(Hash)

      before = @error_count
      parse_id(key, raw)
      name = read_field(raw, "name", :string, key, field: "name", required: true)
      parse_scalars = {
        player: read_field(raw, "player", :string, key, field: "player"),
        author: read_field(raw, "author", :string, key, field: "author"),
        comment: read_field(raw, "comment", :string, key, field: "comment"),
        raven: read_field(raw, "raven", :natural, key, field: "raven")
      }
      score = parse_score(raw["score"], key)
      event, country = parse_event(raw["event"], key)
      deck_lines = parse_lines(raw["cards"], key, raw.key?("cards"))
      return if @error_count > before

      { deck: { external_id: key, name: }.merge(parse_scalars, score), event:, country:, lines: deck_lines }
    end

    def parse_id(key, raw)
      id = raw["id"]
      if id.nil?
        add(:missing_field, deck_id: key, field: "id")
      elsif !CHECKS[:text].call(id)
        add(:invalid_field, deck_id: key, field: "id", value: show(id))
      elsif id != key
        add(:id_mismatch, deck_id: key, value: id)
      end
    end

    NO_SCORE = { score_round_gw: nil, score_round_vp: nil, score_finals_vp: nil, score_win: nil }.freeze

    def parse_score(raw, deck_id)
      return NO_SCORE if raw.nil?
      return add(:invalid_field, deck_id:, field: "score", value: show(raw)) && NO_SCORE unless raw.is_a?(Hash)

      # The database accepts a score only whole, so an absent subkey is an error.
      {
        score_round_gw: score_field(raw, "round_gw", :natural, deck_id),
        score_round_vp: score_field(raw, "round_vp", :number, deck_id),
        score_finals_vp: score_field(raw, "finals_vp", :number, deck_id),
        score_win: score_field(raw, "win", :boolean, deck_id)
      }
    end

    def score_field(raw, name, type, deck_id)
      value = raw[name]
      return add(:invalid_field, deck_id:, field: "score.#{name}", value: show(value)) && nil unless CHECKS[type].call(value)

      value
    end

    def parse_event(raw, deck_id)
      return [ nil, nil ] if raw.nil? && add(:missing_field, deck_id:, field: "event")
      return [ nil, nil ] if !raw.is_a?(Hash) && add(:invalid_field, deck_id:, field: "event", value: show(raw))

      name = read_field(raw, "name", :text, deck_id, field: "event.name", required: true)
      date = read_field(raw, "date", :date, deck_id, field: "event.date", required: true)
      attrs = {
        name:, date:,
        end_date: read_field(raw, "end_date", :date, deck_id, field: "event.end_date"),
        place: read_field(raw, "place", :string, deck_id, field: "event.place"),
        format: read_field(raw, "format", :string, deck_id, field: "event.format"),
        url: read_field(raw, "url", :string, deck_id, field: "event.url"),
        online: read_field(raw, "online", :boolean, deck_id, field: "event.online"),
        finals: read_field(raw, "finals", :boolean, deck_id, field: "event.finals"),
        players_count: read_field(raw, "players_count", :natural, deck_id, field: "event.players_count"),
        rounds: read_field(raw, "rounds", :natural, deck_id, field: "event.rounds")
      }
      country = parse_country(raw["country"], deck_id)
      return [ nil, country ] unless name && date

      key = Event.identity_key_for(url: attrs[:url], name:, date:, place: attrs[:place], country_code: country&.fetch(:code))
      [ attrs.merge(identity_key: key, country_code: country&.fetch(:code)), country ]
    end

    def parse_country(raw, deck_id)
      return if raw.nil?
      return add(:invalid_field, deck_id:, field: "event.country", value: show(raw)) && nil unless raw.is_a?(Hash)

      code = read_field(raw, "code", :text, deck_id, field: "event.country.code", required: true)
      name = read_field(raw, "name", :text, deck_id, field: "event.country.name", required: true)
      country = {
        code:, name:,
        continent: read_field(raw, "continent", :string, deck_id, field: "event.country.continent"),
        flag: read_field(raw, "flag", :string, deck_id, field: "event.country.flag")
      }
      country if code && name
    end

    def parse_lines(raw, deck_id, present)
      return add(:missing_field, deck_id:, field: "cards") && [] unless present
      return add(:invalid_field, deck_id:, field: "cards", value: show(raw)) && [] unless raw.is_a?(Array) && raw.any?

      seen = {}
      raw.each_with_index.filter_map do |line, index|
        parse_line(line, index, deck_id, seen)
      end
    end

    def parse_line(raw, index, deck_id, seen)
      field = "cards[#{index}]"
      return add(:invalid_field, deck_id:, field:, value: show(raw)) && nil unless raw.is_a?(Hash)

      id = read_field(raw, "id", :positive, deck_id, field: "#{field}.id", required: true)
      count = read_field(raw, "count", :count, deck_id, field: "#{field}.count", required: true, card_id: id)
      kind = parse_kind(raw["kind"], deck_id, field, id)
      printed_name = read_field(raw, "printed_name", :text, deck_id, field: "#{field}.printed_name", required: true, card_id: id)
      optional = %w[suffix unicity_suffix comment].to_h do |name|
        [ name.to_sym, read_field(raw, name, :string, deck_id, field: "#{field}.#{name}", card_id: id) ]
      end
      types = parse_types(raw["types"], deck_id, field, id)
      add(:duplicate_card, deck_id:, card_id: id) if id && seen[id]
      seen[id] = true if id

      { external_card_id: id, kind:, count:, position: index, printed_name:, card_types: types }.merge(optional)
    end

    def parse_kind(raw, deck_id, field, card_id)
      return add(:missing_field, deck_id:, field: "#{field}.kind", card_id:) && nil if raw.nil?

      KINDS[raw] || (add(:invalid_field, deck_id:, field: "#{field}.kind", card_id:, value: show(raw)) && nil)
    end

    def parse_types(raw, deck_id, field, card_id)
      return if raw.nil?
      return add(:invalid_field, deck_id:, field: "#{field}.types", card_id:, value: show(raw)) && nil unless raw.is_a?(Array) && raw.all?(String)

      raw.join("/").presence
    end

    # Fetches one hash value: absent/null is nil (an error when required), a wrong
    # type is `invalid_field`. Dates come back as Date.
    def read_field(hash, name, type, deck_id, field:, required: false, card_id: nil)
      value = hash[name]
      if value.nil?
        add(:missing_field, deck_id:, field:, card_id:) if required
        return
      end
      return add(:invalid_field, deck_id:, field:, card_id:, value: show(value)) && nil unless CHECKS[type].call(value)

      type == :date ? Date.iso8601(value) : value
    end

    def blank_to_nil(value) = value == "" ? nil : value

    def show(value) = value.inspect.truncate(100)

    # Counts every error but keeps only the first MAX_LISTED_ERRORS; returns true.
    def add(key, **fields)
      @error_count += 1
      @errors << ImportError.new(key:, **fields) if @errors.size < MAX_LISTED_ERRORS
      true
    end
  end
end
