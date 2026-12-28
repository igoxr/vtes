module Catalog
  # The values each kind offers in the search form (CAT-10, CAT-25..28,
  # CAT-32). Attribute values are the distinct ones published for that kind;
  # categories of the other kind are empty. Expansions and sects are the fixed
  # ordered lists. Disciplines, precons and artists are [label, value] pairs;
  # superior_disciplines lists the codes some card of the kind has at superior
  # level (only crypt), so a chip offers that level only when it exists (LRF-07).
  module FilterOptions
    SECTS = %w[any not_required camarilla sabbat laibon independent anarch imbued].freeze

    Options = Data.define(
      :clans, :disciplines, :superior_disciplines, :capacities, :groups, :sects, :titles, :traits, :types,
      :pool_costs, :blood_costs, :conviction_costs, :expansions, :precons, :artists
    )

    def self.for(kind)
      kind = CardSearch::KINDS.include?(kind.to_s) ? kind.to_s : CardSearch::KINDS.first
      cards = Card.active.where(kind:)
      crypt = kind == "crypt"

      Options.new(
        clans: Clan.joins(:cards).merge(cards).distinct.order(:name).pluck(:name),
        disciplines: disciplines(cards, crypt),
        superior_disciplines: crypt ? superior_disciplines(cards) : [],
        capacities: crypt ? cards.where.not(capacity: nil).distinct.order(:capacity).pluck(:capacity) : [],
        groups: crypt ? cards.where.not(crypt_group: nil).distinct.order(:crypt_group).pluck(:crypt_group) : [],
        sects: SECTS,
        titles: attribute_values(cards, "title"),
        traits: traits(cards),
        types: crypt ? [] : CardType.joins(:cards).merge(cards).distinct.order(:name).pluck(:name),
        pool_costs: crypt ? [] : costs(cards, :pool_cost),
        blood_costs: crypt ? [] : costs(cards, :blood_cost),
        conviction_costs: crypt ? [] : costs(cards, :conviction_cost),
        expansions: Expansions::OPTIONS,
        precons: precons(cards),
        artists: Artist.joins(:cards).merge(cards).distinct.order(:name).pluck(:name, :id)
      )
    end

    def self.disciplines(cards, crypt)
      links = crypt ? CardDiscipline : CardDisciplineRequirement
      Discipline.where(id: links.where(card_id: cards.select(:id)).select(:discipline_id)).order(:name).pluck(:name, :abbrev)
    end

    def self.superior_disciplines(cards)
      Discipline.where(id: CardDiscipline.where(card_id: cards.select(:id), level: "superior").select(:discipline_id)).order(:abbrev).pluck(:abbrev)
    end

    def self.attribute_values(cards, category)
      CardAttribute.where(card_id: cards.select(:id), category:).distinct.order(:value).pluck(:value)
    end

    # The structured traits, with "banned" taken from the current banlist (FMT-25).
    def self.traits(cards)
      listed = attribute_values(cards, "trait") - [ "banned" ]
      listed << "banned" if cards.where(id: Banlist.banned_card_ids).exists?
      listed.sort
    end

    # Numeric costs in numeric order, then the others (X).
    def self.costs(cards, column)
      cards.where.not(column => nil).distinct.pluck(column)
           .sort_by { |cost| [ Integer(cost, 10, exception: false) ? 0 : 1, cost.to_i, cost ] }
    end

    # ["SET code", "<card_set_id>:<code>"] for every segment outside C U R V.
    def self.precons(cards)
      PrintingSegment.joins(printing: :card_set)
                     .where(printings: { card_id: cards.select(:id), retired_at: nil })
                     .where.not(code: [ "", *PrintingSegment::RARITY_CODES ])
                     .distinct.pluck("card_sets.abbrev", "card_sets.id", :code)
                     .map { |abbrev, set_id, code| [ "#{abbrev} #{code}", "#{set_id}:#{code}" ] }
                     .sort
    end
    private_class_method :disciplines, :superior_disciplines, :attribute_values, :traits, :costs, :precons
  end
end
