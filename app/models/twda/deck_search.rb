module Twda
  # Turns request parameters into one page of TWDA decks (TWDA-11..15, 18, 21).
  # Every criterion combines with the others by AND. Unknown parameters are
  # dropped and invalid values fall back to their defaults; `criteria` holds
  # only what was applied, so links can carry it to other pages and sorts.
  class DeckSearch
    PER_PAGE = 50
    MAX_TERM_LENGTH = 200
    YEARS = 1990..2100
    NO_CLAN = "none"
    NO_STRATEGY = "none"
    DEFAULT_SORT = "date"
    TEXT_COLUMNS = {
      "q" => %w[twda_decks.name twda_events.name twda_decks.player],
      "event" => %w[twda_events.name],
      "player" => %w[twda_decks.player]
    }.freeze
    # Fixed directions with the external ID as the stable tie-break (TWDA-14).
    SORTS = {
      "date" => "twda_events.date DESC, twda_decks.external_id",
      "name" => "lower(unaccent(twda_decks.name)), twda_decks.external_id",
      "event" => "lower(unaccent(twda_events.name)), twda_events.date DESC, twda_decks.external_id",
      "player" => "lower(unaccent(twda_decks.player)), twda_decks.external_id"
    }.freeze
    PLAIN_KEYS = %w[clan discipline archetype card strategy].freeze

    attr_reader :criteria

    def initialize(params = {})
      params = (params.respond_to?(:to_unsafe_h) ? params.to_unsafe_h : params.to_h).stringify_keys
      @criteria = normalize(params)
    end

    # nil, or :card_not_found when the card name matches no catalog card.
    def card_error
      card_ids
      @card_error
    end

    def sort = criteria.fetch("sort", DEFAULT_SORT)

    # A page past the last one skips the records query.
    def results(page: 1)
      page = [ Integer(page.to_s, 10, exception: false).to_i, 1 ].max
      return Catalog::ResultPage.new(records: [], page:, per_page: PER_PAGE, total_count: 0) if card_error

      total_count = relation.count
      offset = (page - 1) * PER_PAGE
      records = if offset < total_count
        relation.with_effective_strategy.includes(:archetype_disciplines, event: :country).order(Arel.sql(SORTS.fetch(sort))).limit(PER_PAGE).offset(offset).to_a
      else
        []
      end
      Catalog::ResultPage.new(records:, page:, per_page: PER_PAGE, total_count:)
    end

    # Choices for the filter form: years, archetype clans and tag disciplines
    # present, and every configured strategy by name (STRAT-06).
    def options
      {
        years: Event.joins(:decks).distinct.pluck(Arel.sql("EXTRACT(YEAR FROM twda_events.date)::integer")).sort.reverse,
        clans: Deck.where.not(archetype_clan: nil).distinct.pluck(:archetype_clan).sort_by { [ I18n.transliterate(_1).downcase, _1 ] },
        disciplines: ArchetypeDiscipline.distinct.pluck(:discipline_abbrev).sort_by { [ _1.downcase, _1 ] },
        strategies: Strategy.order(:name).to_a
      }
    end

    private

    def relation
      @relation ||= begin
        scope = TEXT_COLUMNS.reduce(Deck.with_strategy_correction.joins(:event)) { |current, (key, columns)| text_filter(current, key, columns) }
        scope = year_filter(scope)
        scope = clan_filter(scope)
        scope = strategy_filter(scope)
        scope = scope.where(archetype_label: criteria["archetype"]) if criteria["archetype"]
        if criteria["discipline"]
          scope = scope.where(<<~SQL.squish, abbrev: criteria["discipline"])
            EXISTS (SELECT 1 FROM twda_archetype_disciplines t
                    WHERE t.twda_deck_id = twda_decks.id AND t.discipline_abbrev = :abbrev)
          SQL
        end
        scope = card_filter(scope, [ criteria["card_id"].to_i ]) if criteria["card_id"]
        scope = card_filter(scope, card_ids) if criteria["card"]
        scope
      end
    end

    def text_filter(scope, key, columns)
      return scope unless criteria[key]

      pattern = "%#{ActiveRecord::Base.sanitize_sql_like(criteria[key])}%"
      scope.where(columns.map { "unaccent(#{_1}) ILIKE unaccent(:pattern)" }.join(" OR "), pattern:)
    end

    def year_filter(scope)
      return scope unless criteria["year"]

      year = criteria["year"].to_i
      scope.where("twda_events.date >= ? AND twda_events.date < ?", Date.new(year), Date.new(year + 1))
    end

    def clan_filter(scope)
      return scope unless criteria["clan"]

      scope.where(archetype_clan: criteria["clan"] == NO_CLAN ? nil : criteria["clan"])
    end

    # By the effective category's key; `none` is an empty category (STRAT-06).
    def strategy_filter(scope)
      return scope unless criteria["strategy"]
      return scope.where("#{Deck::EFFECTIVE_STRATEGY_SQL} IS NULL") if criteria["strategy"] == NO_STRATEGY

      scope.where("#{Deck::EFFECTIVE_STRATEGY_SQL} = (SELECT id FROM strategies WHERE key = :key)", key: criteria["strategy"])
    end

    # Only resolved lines match: an unresolved line has no card_id (TWDA-18).
    def card_filter(scope, ids)
      scope.where(<<~SQL.squish, ids:)
        EXISTS (SELECT 1 FROM twda_deck_cards l WHERE l.twda_deck_id = twda_decks.id AND l.card_id IN (:ids))
      SQL
    end

    # Catalog cards with that name, ignoring case and accents; homonyms all count.
    def card_ids
      return @card_ids if defined?(@card_ids)
      return @card_ids = nil unless criteria["card"]

      @card_ids = Card.where("lower(name_search) = lower(unaccent(?))", criteria["card"]).pluck(:id)
      @card_error = :card_not_found if @card_ids.empty?
      @card_ids
    end

    def normalize(params)
      text = ->(key) { params[key].is_a?(String) ? params[key].strip.first(MAX_TERM_LENGTH).presence : nil }
      year = Integer(text.call("year").to_s, 10, exception: false)
      card_id = Integer(text.call("card_id").to_s, 10, exception: false)

      TEXT_COLUMNS.keys.index_with(&text)
        .merge(PLAIN_KEYS.index_with(&text))
        .merge(
          "year" => (year.to_s if YEARS.cover?(year)),
          "card_id" => (card_id.to_s if card_id && (1...2**63).cover?(card_id)),
          "sort" => (params["sort"] if SORTS.key?(params["sort"]) && params["sort"] != DEFAULT_SORT)
        ).compact
    end
  end
end
