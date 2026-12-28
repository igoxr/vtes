class Deck
  # Cards that winning TWDA decks play together with the cards of one deck
  # (SUG-01..16). The deck's cards are the seeds; a TWDA deck supports a
  # candidate when it holds the candidate and at least one seed, counted once
  # per candidate. Only public TWDA lines are evidence, computed on demand
  # with a fixed number of aggregate queries. Read-only.
  class Suggestions
    PER_PAGE = 50
    SECTIONS = %w[all crypt library].freeze
    FLAGS = %w[exclude_present legal_groups owned only_owned].freeze
    DEFAULTS = { "section" => "all", "exclude_present" => "1", "legal_groups" => "1", "owned" => "0", "only_owned" => "0" }.freeze
    F5_ORDER = "candidates.support DESC, lower(unaccent(cards.name)), cards.id".freeze

    Row = Data.define(:card, :support, :frequency, :pair, :other_pairs, :owned, :affinity)
    # A seed seen with a candidate: decks holding both, and decks holding the
    # seed. A row's `pair` is the one seen most often (SUG-04).
    Pair = Data.define(:seed, :together, :seed_total)
    # The factor that weighted the candidate's order (STY-07, STY-10), the
    # profile dimensions it could be compared on (none: factor 1, STY-11) and
    # its buckets found in the profile (STY-08).
    Affinity = Data.define(:factor, :comparable, :matches)
    # A candidate's bucket with copies in the profile and the profile's share
    # of that bucket over its section.
    Match = Data.define(:dimension, :bucket, :share)
    NEUTRAL = Affinity.new(factor: BigDecimal("1"), comparable: [], matches: [])

    attr_reader :criteria

    def initialize(deck, user, params = {})
      @deck = deck
      @user = user
      params = (params.respond_to?(:to_unsafe_h) ? params.to_unsafe_h : params.to_h).stringify_keys
      # The style flag is the user's saved preference, never a parameter (USA-50).
      @criteria = normalize(params).merge("style" => user.prioritize_style ? "1" : "0")
    end

    # The criteria the URL carries: pagination links keep these (USA-52).
    def filters
      criteria.except("style")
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

    # One page of candidates by support, then normalized name, then id. With
    # style=1 and a profile to compare, by support × affinity factor first,
    # before the page is cut (STY-07). A page past the last one skips the
    # records query. `per_page` is the size of the page: the compact list of the
    # deck page asks for fewer (LAY-68).
    def results(page: 1, per_page: PER_PAGE)
      page = [ Integer(page.to_s, 10, exception: false).to_i, 1 ].max
      return Catalog::ResultPage.new(records: [], page:, per_page:, total_count: 0) if base_total.zero?

      total_count = relation.count
      offset = (page - 1) * per_page
      cards = if offset < total_count
        scope = relation.select("cards.*, candidates.support")
        scope = if weighted?
          scope.joins(affinity_join).select("m.affinity_factor")
            .order(Arel.sql("candidates.support * m.affinity_factor DESC, #{F5_ORDER}"))
        else
          scope.order(Arel.sql(F5_ORDER))
        end
        scope.limit(per_page).offset(offset).to_a
      else
        []
      end
      pairs = pairs_for(cards.map(&:id))
      owned = owned_by_card(cards.map(&:id)) if show_owned?
      affinities = affinities_for(cards) if criteria["style"] == "1"
      records = cards.map do |card|
        pair, *other_pairs = pairs[card.id]
        Row.new(card:, support: card.support, frequency: Rational(card.support, base_total), pair:, other_pairs:,
          owned: owned&.fetch(card.id, 0), affinity: affinities&.fetch(card.id))
      end
      Catalog::ResultPage.new(records:, page:, per_page:, total_count:)
    end

    # The legal groups filter is hiding every grouped crypt card because the
    # deck's crypt is already illegal (USA-07).
    def illegal_crypt_notice?
      criteria["legal_groups"] == "1" && criteria["section"] != "library" &&
        !Deck::Legality.groups_legal?(current_crypt_groups, span: ruleset&.crypt_group_span)
    end

    # The owned copies are shown when highlighted (SUG-08) or when they are
    # what filters the list (USA-11).
    def show_owned?
      criteria["owned"] == "1" || criteria["only_owned"] == "1"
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

    # { candidate_id => [ Pair ] } in three queries whatever the page size. A
    # candidate that is itself a seed never pairs with itself. Pairs go by decks
    # in common, then the seed's normalized name, then its id (SUG-14, USA-41).
    def pairs_for(card_ids)
      return {} if card_ids.empty?

      found = Twda::DeckCard.from("twda_deck_cards c")
        .joins("JOIN twda_deck_cards s ON s.twda_deck_id = c.twda_deck_id AND s.card_id <> c.card_id")
        .joins("JOIN cards seed_card ON seed_card.id = s.card_id")
        .where(c: { card_id: card_ids })
        .where("s.card_id IN (#{seed_ids.to_sql})")
        .group("c.card_id", "s.card_id", "seed_card.name")
        .select("c.card_id AS candidate_id, s.card_id AS seed_id, COUNT(DISTINCT c.twda_deck_id) AS together")
        .order(Arel.sql("c.card_id, together DESC, lower(unaccent(seed_card.name)), s.card_id"))
        .map { [ _1.candidate_id, _1.seed_id, _1.together ] }
      return {} if found.empty?

      seed_ids_shown = found.map(&:second).uniq
      seeds = Card.where(id: seed_ids_shown).index_by(&:id)
      seed_totals = Twda::DeckCard.where(card_id: seed_ids_shown).group(:card_id).distinct.count(:twda_deck_id)
      found.group_by(&:first).transform_values do |lines|
        lines.map { |_, seed_id, together| Pair.new(seed: seeds[seed_id], together:, seed_total: seed_totals[seed_id]) }
      end
    end

    # { card_id => copies the user owns over every printing, condition and
    # language } in one query (SUG-08, AD-005).
    def owned_by_card(card_ids)
      return {} if card_ids.empty?

      CollectionItem.joins(:printing).where(user_id: @user.id, printings: { card_id: card_ids })
        .group("printings.card_id").sum(:quantity)
    end

    def relation
      scope = Card.active.joins("JOIN (#{candidates.to_sql}) candidates ON candidates.card_id = cards.id")
      scope = scope.where(kind: criteria["section"]) unless criteria["section"] == "all"
      scope = scope.where.not(id: seed_ids) if criteria["exclude_present"] == "1"
      scope = scope.where(id: owned_card_ids) if criteria["only_owned"] == "1"
      if criteria["legal_groups"] == "1"
        scope = scope.where("cards.kind = 'library' OR cards.crypt_group = :any OR cards.crypt_group IN (:allowed)",
          any: Deck::Legality::ANY_GROUP, allowed: allowed_groups)
      end
      scope
    end

    # Cards the user owns in any printing, condition and language (USA-09).
    # A collection item always holds at least one copy.
    def owned_card_ids
      CollectionItem.joins(:printing).where(user_id: @user.id).select("printings.card_id")
    end

    # Concrete catalog groups that keep the deck's crypt groups legal once
    # added, per Deck::Legality (SUG-07). An already illegal deck allows none.
    def allowed_groups
      @allowed_groups ||= Card.active.crypt.where.not(crypt_group: [ nil, Deck::Legality::ANY_GROUP ]).distinct.pluck(:crypt_group)
        .select { Deck::Legality.groups_legal?(current_crypt_groups + [ _1.to_i ], span: ruleset&.crypt_group_span) }
    end

    def ruleset
      @ruleset ||= Format.default&.current_ruleset
    end

    def current_crypt_groups
      @current_crypt_groups ||= Deck::Legality.new(@deck.deck_cards.includes(:card)).crypt_groups
    end

    def profile
      @profile ||= User::StyleProfile.new(@user)
    end

    # Weighting needs style=1 and a profile dimension; otherwise every
    # candidate is neutral and the order is F5's (STY-04, STY-09, STY-11).
    def weighted?
      criteria["style"] == "1" && profile.dimensions.any?
    end

    # { card_id => Affinity } for the page. The factor is the one read from
    # SQL, the one that ordered the page; Ruby only lists the buckets.
    def affinities_for(cards)
      return cards.to_h { [ _1.id, NEUTRAL ] } unless weighted?

      ActiveRecord::Associations::Preloader.new(records: cards,
        associations: [ :clans, :card_types, { card_discipline_requirements: :discipline } ]).call
      cards.to_h do |card|
        buckets = comparable_buckets(card)
        matches = buckets.flat_map do |dimension, names|
          names.select { profile.dimensions[dimension].key?(_1) }
            .map { Match.new(dimension:, bucket: _1, share: profile.share(dimension, _1)) }
        end
        [ card.id, Affinity.new(factor: card.affinity_factor, comparable: buckets.keys, matches:) ]
      end
    end

    # { dimension => candidate buckets } for the dimensions the candidate can
    # be compared on, by the same rule as `affinity_join`.
    def comparable_buckets(card)
      dimensions = profile.dimensions
      buckets = {}
      if card.crypt?
        clans = card.clans.map(&:name).uniq.sort
        buckets["clan"] = clans if dimensions.key?("clan") && clans.any?
      else
        types = card.card_types.map(&:name).uniq.sort
        buckets["type"] = types if dimensions.key?("type") && types.any?
        if dimensions.key?("discipline")
          names = card.card_discipline_requirements.map { _1.discipline.name }.uniq.sort
          buckets["discipline"] = names.empty? ? [ :none ] : names
        end
      end
      buckets
    end

    # The profile as rows (dimension, bucket, copies, top); `:none` is ''.
    def profile_values
      @profile_values ||= begin
        rows = profile.dimensions.flat_map do |dimension, counts|
          top = counts.values.max
          counts.map do |bucket, copies|
            ActiveRecord::Base.sanitize_sql_array([ "(?::text, ?::text, ?::integer, ?::integer)",
              dimension, bucket == :none ? "" : bucket, copies, top ])
          end
        end
        "(VALUES #{rows.join(', ')}) AS p(dimension, bucket, copies, top)"
      end
    end

    # The affinity factor as column m.affinity_factor (STY-10, STY-11). Per
    # dimension, the candidate's best bucket weight relative to the profile's
    # top bucket (0 if none is in the profile, NULL if not comparable); the
    # factor is 0.75 + 0.5 × their mean, or 1 with no comparable dimension.
    def affinity_join
      dimensions = profile.dimensions
      weight = "MAX(COALESCE(p.copies::numeric / p.top, 0))"
      on = ->(dimension, column) { "LEFT JOIN #{profile_values} ON p.dimension = '#{dimension}' AND p.bucket = #{column}" }
      clan = if dimensions.key?("clan")
        "CASE WHEN cards.kind = 'crypt' THEN (SELECT #{weight} FROM card_clans cc JOIN clans c ON c.id = cc.clan_id " \
          "#{on.("clan", "c.name")} WHERE cc.card_id = cards.id) END"
      end
      type = if dimensions.key?("type")
        "CASE WHEN cards.kind = 'library' THEN (SELECT #{weight} FROM card_card_types ct " \
          "JOIN card_types t ON t.id = ct.card_type_id #{on.("type", "t.name")} WHERE ct.card_id = cards.id) END"
      end
      discipline = if dimensions.key?("discipline")
        "CASE WHEN cards.kind = 'library' THEN COALESCE((SELECT #{weight} FROM card_discipline_requirements r " \
          "JOIN disciplines d ON d.id = r.discipline_id #{on.("discipline", "d.name")} WHERE r.card_id = cards.id), " \
          "(SELECT p.copies::numeric / p.top FROM #{profile_values} WHERE p.dimension = 'discipline' AND p.bucket = ''), 0) END"
      end

      <<~SQL.squish
        LEFT JOIN LATERAL (
          SELECT CASE WHEN n = 0 THEN 1::numeric ELSE ROUND(0.75 + 0.5 * total / n, 4) END AS affinity_factor
          FROM (
            SELECT COALESCE(clan_match, 0) + COALESCE(type_match, 0) + COALESCE(discipline_match, 0) AS total,
              (clan_match IS NOT NULL)::int + (type_match IS NOT NULL)::int + (discipline_match IS NOT NULL)::int AS n
            FROM (
              SELECT #{clan || 'NULL::numeric'} AS clan_match, #{type || 'NULL::numeric'} AS type_match,
                #{discipline || 'NULL::numeric'} AS discipline_match
            ) matches
          ) agg
        ) m ON true
      SQL
    end

    # Unknown or invalid values fall back to the defaults.
    def normalize(params)
      section = params["section"] if SECTIONS.include?(params["section"])
      flags = FLAGS.index_with { params[_1] if %w[0 1].include?(params[_1]) }
      DEFAULTS.merge({ "section" => section }.merge(flags).compact)
    end
  end
end
