class Banlist
  # The guard of the migration that drops cards.banned: every value of the column
  # must already be an active ban, of the same year, in the current banlist.
  class ColumnParity
    class Mismatch < StandardError; end

    # `years` is { card_id => year } as read from the column.
    def self.check!(years, banlist: Banlist.current)
      listed = banlist&.active_years || {}
      missing = years.reject { |card_id, year| listed[card_id] == year.to_i }.keys
      return if missing.empty?

      raise Mismatch, "cards.banned without a matching banlist entry, nothing removed: card ids #{missing.sort.join(", ")}"
    end
  end
end
