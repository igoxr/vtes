module Catalog
  module Search
    # Substring match on the unaccented name and/or text, ignoring case and
    # accents (CAT-09, CAT-22). `%` and `_` in the term are literal.
    module TextTerm
      COLUMNS = { "all" => %w[name_search text_search], "name" => %w[name_search], "text" => %w[text_search] }.freeze

      def self.apply(relation, criteria)
        term = criteria["q"]
        return relation if term.blank?

        pattern = "%#{ActiveRecord::Base.sanitize_sql_like(term)}%"
        clauses = COLUMNS.fetch(criteria["scope"]).map { |column| "cards.#{column} ILIKE unaccent(:pattern)" }
        relation.where(clauses.join(" OR "), pattern:)
      end
    end
  end
end
