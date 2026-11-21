module Catalog
  module Search
    # Regex mode (CAT-23, CAT-24): the pattern is validated by PostgreSQL itself
    # (ARE, not Ruby's engine) and runs case- and accent-insensitively on the
    # unaccented columns under a statement timeout that guards against ReDoS.
    module RegexTerm
      TIMEOUT = "2s"
      MAX_LENGTH = 200

      # nil, :invalid_regex or :regex_timeout. Never applies the pattern to cards.
      def self.validate(pattern)
        return :invalid_regex if pattern.length > MAX_LENGTH

        timed { Card.connection.select_value(Card.sanitize_sql_array([ "SELECT '' ~* unaccent(?)", pattern ])) }
        nil
      rescue ActiveRecord::QueryCanceled
        :regex_timeout
      rescue ActiveRecord::StatementInvalid => error
        raise unless error.cause.is_a?(PG::InvalidRegularExpression)

        :invalid_regex
      end

      def self.apply(relation, criteria)
        clauses = TextTerm::COLUMNS.fetch(criteria["scope"]).map { |column| "cards.#{column} ~* unaccent(:pattern)" }
        relation.where(clauses.join(" OR "), pattern: criteria["q"])
      end

      # Runs the block in a savepoint under the timeout and returns its value.
      # The savepoint is always rolled back, so the SET LOCAL never outlives
      # the block, even inside an outer transaction. Raises
      # ActiveRecord::QueryCanceled on timeout.
      def self.timed
        result = nil
        Card.transaction(requires_new: true) do
          Card.connection.execute(Card.sanitize_sql_array([ "SET LOCAL statement_timeout = ?", TIMEOUT ]))
          result = yield
          raise ActiveRecord::Rollback
        end
        result
      end
    end
  end
end
