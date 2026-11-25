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
    # The seed seen most often with a candidate: decks holding both, and
    # decks holding the seed (SUG-04).
    Pair = Data.define(:seed, :together, :seed_total)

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
      pairs = pairs_for(cards.map(&:id))
      owned = owned_by_card(cards.map(&:id)) if criteria["owned"] == "1"
      records = cards.map do |card|
        Row.new(card:, support: card.support, frequency: Rational(card.support, base_total), pair: pairs[card.id],
          owned: owned&.fetch(card.id, 0))
      end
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

    # { candidate_id => Pair } in three queries whatever the page size. A
    # candidate that is itself a seed never pairs with itself. Ties go to the
    # seed's normalized name, then its id (SUG-14).
    def pairs_for(card_ids)
      return {} if card_ids.empty?

      best = Twda::DeckCard.from("twda_deck_cards c")
        .joins("JOIN twda_deck_cards s ON s.twda_deck_id = c.twda_deck_id AND s.card_id <> c.card_id")
        .joins("JOIN cards seed_card ON seed_card.id = s.card_id")
        .where(c: { card_id: card_ids })
        .where("s.card_id IN (#{seed_ids.to_sql})")
        .group("c.card_id", "s.card_id", "seed_card.name")
        .select("DISTINCT ON (c.card_id) c.card_id AS candidate_id, s.card_id AS seed_id, COUNT(DISTINCT c.twda_deck_id) AS together")
        .order(Arel.sql("c.card_id, together DESC, lower(unaccent(seed_card.name)), s.card_id"))
        .map { [ _1.candidate_id, _1.seed_id, _1.together ] }
      return {} if best.empty?

      seed_ids_shown = best.map(&:second).uniq
      seeds = Card.where(id: seed_ids_shown).index_by(&:id)
      seed_totals = Twda::DeckCard.where(card_id: seed_ids_shown).group(:card_id).distinct.count(:twda_deck_id)
      best.to_h { |candidate_id, seed_id, together| [ candidate_id, Pair.new(seed: seeds[seed_id], together:, seed_total: seed_totals[seed_id]) ] }
    end

    # { card_id => copies the user owns over every printing, condition and
    # language } in one query (SUG-08, AD-005).
    def owned_by_card(card_ids)
      return {} if card_ids.empty?

      CollectionItem.joins(:printing).where(user_id: @user.id, printings: { card_id: card_ids })
        .group("printings.card_id").sum(:quantity)
    end

    def relation
      scope = Card.joins("JOIN (#{candidates.to_sql}) candidates ON candidates.card_id = cards.id")
      scope = scope.where(kind: criteria["section"]) unless criteria["section"] == "all"
      scope = scope.where.not(id: seed_ids) if criteria["exclude_present"] == "1"
      if criteria["legal_groups"] == "1"
        scope = scope.where("cards.kind = 'library' OR cards.crypt_group = :any OR cards.crypt_group IN (:allowed)",
          any: Deck::Legality::ANY_GROUP, allowed: allowed_groups)
      end
      scope
    end

    # Concrete catalog groups that keep the deck's crypt groups legal once
    # added, per Deck::Legality (SUG-07). An already illegal deck allows none.
    def allowed_groups
      @allowed_groups ||= begin
        current = Deck::Legality.new(@deck.deck_cards.includes(:card)).crypt_groups
        Card.crypt.where.not(crypt_group: [ nil, Deck::Legality::ANY_GROUP ]).distinct.pluck(:crypt_group)
          .select { Deck::Legality.groups_legal?(current + [ _1.to_i ]) }
      end
    end

    # Unknown or invalid values fall back to the defaults.
    def normalize(params)
      section = params["section"] if SECTIONS.include?(params["section"])
      flags = FLAGS.index_with { params[_1] if %w[0 1].include?(params[_1]) }
      DEFAULTS.merge({ "section" => section }.merge(flags).compact)
    end
  end
end
