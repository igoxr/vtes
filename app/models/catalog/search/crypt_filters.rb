module Catalog
  module Search
    # Crypt attribute filters (CAT-10, CAT-11, CAT-12): every selected
    # category narrows the result (AND); values within one category are OR.
    module CryptFilters
      KEYS = %w[clans disciplines capacities groups sects titles traits].freeze

      def self.apply(relation, criteria)
        relation = CardConditions.clans(relation, criteria["clans"]) if criteria["clans"]
        relation = disciplines(relation, criteria["disciplines"]) if criteria["disciplines"]
        relation = relation.where(capacity: CardConditions.integers(criteria["capacities"])) if criteria["capacities"]
        relation = relation.where(crypt_group: criteria["groups"]) if criteria["groups"]
        relation = CardConditions.sects(relation, criteria["sects"]) if criteria["sects"]
        relation = CardConditions.attribute(relation, "title", criteria["titles"]) if criteria["titles"]
        relation = CardConditions.attribute(relation, "trait", criteria["traits"]) if criteria["traits"]
        relation
      end

      # A lowercase code matches any level; an uppercase code only superior.
      def self.disciplines(relation, values)
        any_level = values.grep(/\A[a-z]+\z/)
        superior = values.grep(/\A[A-Z]+\z/).map(&:downcase)
        matches = CardDiscipline.joins(:discipline).where(disciplines: { abbrev: any_level })
                    .or(CardDiscipline.joins(:discipline).where(disciplines: { abbrev: superior }, level: "superior"))
        relation.where(id: matches.select(:card_id))
      end
    end
  end
end
