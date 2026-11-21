module Catalog
  module Search
    # Library attribute filters (CAT-10, CAT-11, CAT-12): every selected
    # category narrows the result (AND); values within one category are OR.
    module LibraryFilters
      KEYS = %w[types disciplines clans sects titles pool_costs blood_costs conviction_costs traits].freeze

      def self.apply(relation, criteria)
        relation = types(relation, criteria["types"]) if criteria["types"]
        relation = disciplines(relation, criteria["disciplines"]) if criteria["disciplines"]
        relation = CardConditions.clans(relation, criteria["clans"]) if criteria["clans"]
        relation = CardConditions.sects(relation, criteria["sects"]) if criteria["sects"]
        relation = CardConditions.attribute(relation, "title", criteria["titles"]) if criteria["titles"]
        relation = relation.where(pool_cost: criteria["pool_costs"]) if criteria["pool_costs"]
        relation = relation.where(blood_cost: criteria["blood_costs"]) if criteria["blood_costs"]
        relation = relation.where(conviction_cost: criteria["conviction_costs"]) if criteria["conviction_costs"]
        relation = CardConditions.attribute(relation, "trait", criteria["traits"]) if criteria["traits"]
        relation
      end

      # Each `/` part of the source Type is its own row, so `Action` matches `Action/Combat`.
      def self.types(relation, values)
        relation.where(id: CardCardType.joins(:card_type).where(card_types: { name: values }).select(:card_id))
      end

      # Any requirement group containing the discipline (abbrev) matches.
      def self.disciplines(relation, values)
        relation.where(id: CardDisciplineRequirement.joins(:discipline).where(disciplines: { abbrev: values }).select(:card_id))
      end
    end
  end
end
