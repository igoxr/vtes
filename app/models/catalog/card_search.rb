module Catalog
  # Turns request parameters into one page of cards of a single kind
  # (CAT-08, CAT-09, CAT-13, CAT-22). Unknown parameters are dropped and
  # invalid values fall back to their defaults.
  class CardSearch
    KINDS = %w[crypt library].freeze
    SCOPES = %w[all name text].freeze
    PER_PAGE = 50
    MAX_TERM_LENGTH = 200

    attr_reader :kind, :criteria

    def initialize(params = {})
      params = (params.respond_to?(:to_unsafe_h) ? params.to_unsafe_h : params.to_h).stringify_keys
      @kind = KINDS.include?(params["kind"]) ? params["kind"] : KINDS.first
      @criteria = normalize(params)
    end

    def results(page: 1)
      page = normalize_page(page)
      relation = Search::TextTerm.apply(Card.where(kind:), criteria)
      ResultPage.new(
        records: relation.order(Arel.sql("lower(cards.name_search), cards.id"))
                         .limit(PER_PAGE).offset((page - 1) * PER_PAGE).to_a,
        page:, per_page: PER_PAGE, total_count: relation.count
      )
    end

    private

    def normalize(params)
      term = params["q"].to_s.strip.first(MAX_TERM_LENGTH)
      {
        "kind" => kind,
        "q" => term.presence,
        "scope" => SCOPES.include?(params["scope"]) ? params["scope"] : SCOPES.first
      }.compact
    end

    def normalize_page(page)
      [ Integer(page.to_s, 10, exception: false).to_i, 1 ].max
    end
  end
end
