module Catalog
  module Search
    # Conditions shared by the crypt and library filters. Each one keeps the
    # cards with at least one of the values (OR within the category, CAT-12);
    # a card without the attribute never matches (CAT-20), and an unknown
    # value matches nothing.
    module CardConditions
      SECTS = %w[camarilla sabbat laibon independent anarch imbued].freeze

      def self.clans(relation, values)
        relation.where(id: CardClan.joins(:clan).where(clans: { name: values }).select(:card_id))
      end

      def self.attribute(relation, category, values)
        relation.where(id: CardAttribute.where(category:, value: values).select(:card_id))
      end

      # `any` removes the filter (CAT-28); `not_required` keeps the cards with
      # no sect attribute (CAT-31), OR'ed with the named sects.
      def self.sects(relation, values)
        return relation if values.include?("any")

        named = attribute(relation, "sect", values & SECTS)
        return named unless values.include?("not_required")

        named.or(relation.where.not(id: CardAttribute.where(category: "sect").select(:card_id)))
      end

      def self.integers(values) = values.filter_map { Integer(_1, 10, exception: false) }
    end
  end
end
