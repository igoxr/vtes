module Catalog
  # Turns request parameters into one page of cards of a single kind
  # (CAT-08, CAT-09, CAT-13, CAT-22, CAT-23, CAT-24). Unknown parameters are
  # dropped and invalid values fall back to their defaults.
  class CardSearch
    KINDS = %w[crypt library].freeze
    SCOPES = %w[all name text].freeze
    PER_PAGE = 50
    MAX_TERM_LENGTH = 200
    FILTERS = { "crypt" => Search::CryptFilters, "library" => Search::LibraryFilters }.freeze

    attr_reader :kind, :criteria

    def initialize(params = {})
      params = (params.respond_to?(:to_unsafe_h) ? params.to_unsafe_h : params.to_h).stringify_keys
      @kind = KINDS.include?(params["kind"]) ? params["kind"] : KINDS.first
      @criteria = normalize(params)
    end

    # nil, :invalid_regex or :regex_timeout (the latter known after #results).
    def error
      return @error if defined?(@error)

      @error = regex? ? Search::RegexTerm.validate(criteria["q"]) : nil
    end

    def results(page: 1)
      page = normalize_page(page)
      return empty_page(page) if error
      return load_page(page) unless regex?

      Search::RegexTerm.timed { load_page(page) }
    rescue ActiveRecord::QueryCanceled
      @error = :regex_timeout
      empty_page(page)
    end

    private

    def regex? = criteria["regex"] == "1" && criteria.key?("q")

    def relation
      @relation ||= begin
        term = regex? ? Search::RegexTerm : Search::TextTerm
        filtered = FILTERS[kind].apply(term.apply(Card.active.where(kind:), criteria), criteria)
        Search::PrintingFilters.apply(filtered, criteria)
      end
    end

    # Loads the records and the count, so nothing lazy escapes a timed block.
    # A page past the last one skips the records query, so a huge page
    # number never reaches the database as an offset.
    def load_page(page)
      total_count = relation.count
      offset = (page - 1) * PER_PAGE
      records = if offset < total_count
        relation.order(Arel.sql("lower(cards.name_search), cards.id")).limit(PER_PAGE).offset(offset).to_a
      else
        []
      end
      ResultPage.new(records:, page:, per_page: PER_PAGE, total_count:)
    end

    def empty_page(page) = ResultPage.new(records: [], page:, per_page: PER_PAGE, total_count: 0)

    # A plain term is capped; a regex is kept whole so RegexTerm rejects it
    # instead of running a truncated pattern.
    def normalize(params)
      regex = params["regex"].to_s == "1" ? "1" : nil
      term = params["q"].to_s.strip
      {
        "kind" => kind,
        "q" => (regex ? term : term.first(MAX_TERM_LENGTH)).presence,
        "scope" => SCOPES.include?(params["scope"]) ? params["scope"] : SCOPES.first,
        "regex" => regex,
        "set_mode" => params["set_mode"].presence_in(Search::PrintingFilters::SET_MODES),
        "print_status" => params["print_status"].presence_in(Search::PrintingFilters::PRINT_STATUSES)
      }.merge(filter_values(params)).compact
    end

    # Array filters of the kind: blank values dropped, duplicates removed,
    # and a category without values left out.
    def filter_values(params)
      (FILTERS[kind]::KEYS + Search::PrintingFilters::KEYS).index_with do |key|
        Array(params[key]).map { _1.to_s.strip }.compact_blank.uniq.presence
      end
    end

    def normalize_page(page)
      [ Integer(page.to_s, 10, exception: false).to_i, 1 ].max
    end
  end
end
