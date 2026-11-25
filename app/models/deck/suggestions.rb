class Deck
  # Cards that winning TWDA decks play together with the cards of one deck
  # (SUG-01..16). The deck's cards are the seeds; a TWDA deck supports a
  # candidate when it holds the candidate and at least one seed, counted once
  # per candidate. Only public TWDA lines are evidence, computed on demand
  # with a fixed number of aggregate queries. Read-only.
  class Suggestions
    PER_PAGE = 50
    SECTIONS = %w[all crypt library].freeze
    FLAGS = %w[exclude_present legal_groups owned].freeze
    DEFAULTS = { "section" => "all", "exclude_present" => "1", "legal_groups" => "0", "owned" => "0" }.freeze

    Row = Data.define(:card, :support, :frequency, :pair, :owned)

    attr_reader :criteria

    def initialize(deck, user, params = {})
      @deck = deck
      @user = user
      params = (params.respond_to?(:to_unsafe_h) ? params.to_unsafe_h : params.to_h).stringify_keys
      @criteria = normalize(params)
    end

    # The deck has at least one card to seed the suggestions (SUG-09).
    def seeds?
      @seeds = @deck.deck_cards.exists? if @seeds.nil?
      @seeds
    end

    # TWDA decks holding at least one seed: the denominator of the frequency.
    def base_total
      @base_total ||= seeds? ? Twda::DeckCard.where(card_id: seed_ids).distinct.count(:twda_deck_id) : 0
    end

    # One page of candidates by support, then normalized name, then id.
    # A page past the last one skips the records query.
    def results(page: 1)
      page = [ Integer(page.to_s, 10, exception: false).to_i, 1 ].max
      return Catalog::ResultPage.new(records: [], page:, per_page: PER_PAGE, total_count: 0) if base_total.zero?

      total_count = relation.count
      offset = (page - 1) * PER_PAGE
      cards = if offset < total_count
        relation.select("cards.*, candidates.support")
          .order(Arel.sql("candidates.support DESC, lower(unaccent(cards.name)), cards.id"))
          .limit(PER_PAGE).offset(offset).to_a
      else
        []
      end
      records = cards.map { Row.new(card: _1, support: _1.support, frequency: Rational(_1.support, base_total), pair: nil, owned: nil) }
      Catalog::ResultPage.new(records:, page:, per_page: PER_PAGE, total_count:)
    end

    private

    def seed_ids
      @deck.deck_cards.select(:card_id)
    end

    # Resolved lines only (SUG-15); each supporting deck once per card (SUG-02).
    def candidates
      Twda::DeckCard.where.not(card_id: nil)
        .where(twda_deck_id: Twda::DeckCard.where(card_id: seed_ids).select(:twda_deck_id))
        .group(:card_id)
        .select("twda_deck_cards.card_id, COUNT(DISTINCT twda_deck_cards.twda_deck_id) AS support")
    end

    def relation
      scope = Card.joins("JOIN (#{candidates.to_sql}) candidates ON candidates.card_id = cards.id")
      scope = scope.where(kind: criteria["section"]) unless criteria["section"] == "all"
      scope = scope.where.not(id: seed_ids) if criteria["exclude_present"] == "1"
      scope
    end

    # Unknown or invalid values fall back to the defaults.
    def normalize(params)
      section = params["section"] if SECTIONS.include?(params["section"])
      flags = FLAGS.index_with { params[_1] if %w[0 1].include?(params[_1]) }
      DEFAULTS.merge({ "section" => section }.merge(flags).compact)
    end
  end
end
