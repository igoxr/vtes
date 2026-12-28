class Banlist
  # Version 1 out of the bans the catalog already holds (FMT-37). Does nothing
  # when there is a banlist or no banned card.
  class Backfill
    def self.call(years, source_url:, today: Date.current)
      return if years.empty? || Banlist.exists?

      Banlist.transaction do
        banlist = Banlist.create!(version: 1, effective_on: today, source_url:, current: true)
        banlist.entries.insert_all!(years.map { |card_id, banned_year| { card_id:, banned_year: } })
      end
    end
  end
end
