module Catalog
  # Turns the four parsed CSV tables into a Catalog::Dataset, collecting every
  # error instead of stopping at the first. Pure Ruby: no database access.
  class DatasetBuilder
    CRYPT = "vtescrypt.csv".freeze
    LIBRARY = "vteslib.csv".freeze
    META = "vteslibmeta.csv".freeze
    SETS = "vtessets.csv".freeze
    V5 = "V5".freeze

    # Every card hash has the same keys, so the rows can be upserted together.
    KIND_DEFAULTS = { capacity: nil, crypt_group: nil, advanced: false, flavor_text: nil, pool_cost: nil,
                      blood_cost: nil, conviction_cost: nil, burn_option: false, requirement: nil,
                      library_capacity: nil }.freeze

    def initialize(tables)
      @tables = tables
      @errors = []
      @warnings = []
      @cards = {}
      @joins = Hash.new { |hash, key| hash[key] = [] }
      @printings = []
    end

    def build
      sets = build_sets
      rows(CRYPT).each { |row| add_card(:crypt, row) }
      rows(LIBRARY).each { |row| add_card(:library, row) }
      apply_meta
      sets = add_derived_sets(sets)
      warn_unmapped(sets)

      Dataset.new(
        sets: sets.values, cards: @cards.values,
        clans: @joins[:card_clans].map(&:last).uniq,
        card_types: @joins[:card_card_types].map(&:last).uniq,
        artists: @joins[:card_artists].map { |_, name, _| name }.uniq,
        disciplines: (@joins[:card_disciplines].map { _2 } + @joins[:card_discipline_requirements].map { _2 })
                       .uniq.map { |abbrev| [ abbrev, Disciplines::MAP.fetch(abbrev) ] },
        card_clans: @joins[:card_clans], card_card_types: @joins[:card_card_types],
        card_artists: @joins[:card_artists], card_disciplines: @joins[:card_disciplines],
        card_discipline_requirements: @joins[:card_discipline_requirements],
        card_attributes: @joins[:card_attributes], printings: @printings, bans: build_bans,
        errors: @errors, warnings: @warnings
      )
    end

    private

    def rows(name) = @tables.fetch(name).rows

    # { card_id => year } of the `Banned` column (AD-063).
    def build_bans
      @cards.values.filter_map { |card| [ card[:id], card[:banned].to_i ] if card[:banned] }.to_h
    end

    # "  x " -> "x"; "" -> nil (CAT-20: empty values are never invented).
    def value(row, column)
      row[column].to_s.strip.presence
    end

    def error(key, file, row, card_id: nil, value: nil)
      @errors << ImportError.new(key:, file:, line: row.line, card_id:, value:)
    end

    def integer(text)
      Integer(text, 10) if text
    rescue ArgumentError
      nil
    end

    def build_sets
      rows(SETS).each_with_object({}) do |row, sets|
        abbrev = value(row, "Abbrev")
        id = integer(value(row, "Id"))
        date = parse_date(value(row, "Release Date"))
        next error(:invalid_id, SETS, row, value: row["Id"]) unless id
        next error(:invalid_set, SETS, row, value: abbrev) if abbrev.nil? || sets.key?(abbrev)
        next error(:invalid_date, SETS, row, value: row["Release Date"]) if value(row, "Release Date") && date.nil?

        sets[abbrev] = { vekn_id: id, abbrev:, full_name: value(row, "Full Name"), release_date: date,
                         company: value(row, "Company")&.delete_prefix('"')&.delete_suffix('"')&.strip.presence,
                         derived: false }
      end
    end

    def parse_date(text)
      Date.strptime(text, "%Y%m%d") if text
    rescue Date::Error
      nil
    end

    def add_card(kind, row)
      file = kind == :crypt ? CRYPT : LIBRARY
      id = integer(value(row, "Id"))
      return error(:invalid_id, file, row, value: row["Id"]) unless id
      return error(:duplicate_id, file, row, card_id: id) if @cards.key?(id)

      name = value(row, "Name")
      error(:empty_name, file, row, card_id: id) unless name

      card = common_attributes(id, kind, row)
      error(:invalid_ban_year, file, row, card_id: id, value: card[:banned]) if card[:banned] && !card[:banned].match?(/\A\d{4}\z/)
      kind == :crypt ? add_crypt(card, file, row) : add_library(card, file, row)
      @cards[id] = card

      add_lookups(id, kind, row)
      add_printings(id, file, row)
    end

    def common_attributes(id, kind, row)
      { id:, kind: kind.to_s, name: value(row, "Name"), aka: value(row, "Aka"), card_type: value(row, "Type"),
        text: value(row, "Card Text").to_s, banned: value(row, "Banned"), path: value(row, "Path"), **KIND_DEFAULTS }
    end

    def add_crypt(card, file, row)
      capacity = value(row, "Capacity")
      card[:capacity] = integer(capacity)
      error(:invalid_capacity, file, row, card_id: card[:id], value: capacity) if capacity && card[:capacity].nil?
      card[:crypt_group] = value(row, "Group")
      card[:advanced] = value(row, "Adv").present?

      begin
        Disciplines.parse_crypt(value(row, "Disciplines")).uniq(&:first).each do |abbrev, level|
          @joins[:card_disciplines] << [ card[:id], abbrev, level.to_s ]
        end
      rescue Disciplines::Unknown => e
        error(:unknown_discipline, file, row, card_id: card[:id], value: e.message)
      end

      AttributeClassifier.crypt(type: card[:card_type], text: card[:text], title: value(row, "Title"),
                                advanced: card[:advanced], banned: card[:banned])
                         .each { |category, attribute| @joins[:card_attributes] << [ card[:id], category, attribute ] }
    end

    def add_library(card, file, row)
      card.merge!(flavor_text: value(row, "Flavor Text"), pool_cost: value(row, "Pool Cost"),
                  blood_cost: value(row, "Blood Cost"), conviction_cost: value(row, "Conviction Cost"),
                  burn_option: %w[Y Yes].include?(value(row, "Burn Option")),
                  library_capacity: value(row, "Capacity"))
      begin
        Disciplines.parse_library(value(row, "Discipline")).uniq.each do |group, abbrev|
          @joins[:card_discipline_requirements] << [ card[:id], abbrev, group ]
        end
      rescue Disciplines::Unknown => e
        error(:unknown_discipline, file, row, card_id: card[:id], value: e.message)
      end
    end

    def add_lookups(id, kind, row)
      clans = value(row, "Clan").to_s
      clans = kind == :crypt ? [ clans ] : clans.split("/")
      clans.map(&:strip).reject(&:empty?).uniq.each { |clan| @joins[:card_clans] << [ id, clan ] }

      value(row, "Type").to_s.split("/").map(&:strip).reject(&:empty?).uniq
                        .each { |type| @joins[:card_card_types] << [ id, type ] }

      value(row, "Artist").to_s.split(";").map(&:strip).reject(&:empty?).uniq
                          .each.with_index(1) { |artist, position| @joins[:card_artists] << [ id, artist, position ] }
    end

    def add_printings(id, file, row)
      SetField.parse(value(row, "Set")).each do |token|
        segments = token.segments.map { |segment| [ segment.code, segment.quantity ] }
        @printings << { card_id: id, abbrev: token.abbrev, segments: }
      end
    rescue SetField::Invalid => e
      error(:invalid_set, file, row, card_id: id, value: e.message)
    end

    # Requirements from vteslibmeta.csv, joined to library cards by ID (CAT-02, CAT-06).
    def apply_meta
      rows(META).each do |row|
        id = integer(value(row, "Id"))
        card = @cards[id]
        next error(:unknown_card, META, row, card_id: id || row["Id"]) unless card&.fetch(:kind) == "library"

        card[:requirement] = value(row, "Requirement")
      end

      @cards.each_value do |card|
        next unless card[:kind] == "library"

        AttributeClassifier.library(requirement: card[:requirement], burn_option: card[:burn_option], banned: card[:banned])
                           .each { |category, attribute| @joins[:card_attributes] << [ card[:id], category, attribute ] }
      end
    end

    # Abbreviations used by a Set token but missing from vtessets.csv (D1).
    def add_derived_sets(sets)
      @printings.map { _1[:abbrev] }.uniq.each do |abbrev|
        sets[abbrev] ||= { vekn_id: nil, abbrev:, full_name: nil, release_date: nil, company: nil, derived: true }
      end
      sets
    end

    def warn_unmapped(sets)
      sets.each_value do |set|
        next unless Expansions.keys_for(abbrev: set[:abbrev], full_name: set[:full_name], release_date: set[:release_date]).empty?

        @warnings << ImportError.new(key: :unmapped_set, file: SETS, value: set[:abbrev])
      end

      v5_codes = @printings.select { _1[:abbrev] == V5 }.flat_map { |printing| printing[:segments].map(&:first) }
      Expansions.unlisted_v5_segments(v5_codes).each do |code|
        @warnings << ImportError.new(key: :unlisted_v5_segment, value: code)
      end
    end
  end
end
