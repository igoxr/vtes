class Banlist
  # Turns the bans of an imported catalog file into a new banlist version when
  # they differ from the current one (FMT-32, FMT-36). Published versions are
  # never changed.
  class Sync
    Change = Data.define(:banned, :lifted)

    # A file marking no card while bans are active is taken as broken (FMT-34).
    # Writes nothing.
    def self.check(years)
      return if years.any?

      active = Banlist.current&.active_years
      Catalog::ImportError.new(key: :all_bans_missing, value: active.size) if active.present?
    end

    def self.apply(years, present_card_ids, source_url:, today: Date.current)
      new(years, present_card_ids, source_url:, today:).apply
    end

    def initialize(years, present_card_ids, source_url:, today:)
      @years = years
      @present = present_card_ids.to_set
      @source_url = source_url
      @today = today
    end

    # nil when nothing changed. Without a current banlist it creates version 1,
    # even empty, so a successful import always leaves one.
    def apply
      current = Banlist.current
      return publish(current, [], @years.map { |card_id, year| entry(card_id, year) }) unless current

      active = current.active_years
      lifted = active.keys.select { @present.include?(_1) && !@years.key?(_1) }
      return if lifted.empty? && active.merge(@years) == active

      publish(current, current.entries.map { entry(_1.card_id, _1.banned_year, _1.lifted_year) }, [], lifted)
    end

    private
      def entry(card_id, banned_year, lifted_year = nil) = { card_id:, banned_year:, lifted_year: }

      def publish(current, copied, added, lifted = [])
        rows = current ? merged(copied) : added
        rows.each { _1[:lifted_year] = @today.year if _1[:lifted_year].nil? && lifted.include?(_1[:card_id]) }
        banned = current ? rows.select { _1[:lifted_year].nil? }.map { _1[:card_id] } - current.active_years.keys : @years.keys

        current&.update!(current: false)
        banlist = Banlist.create!(version: current ? current.version + 1 : 1, effective_on: @today, source_url: @source_url, current: true)
        banlist.entries.insert_all!(rows) if rows.any?
        Change.new(banned:, lifted:)
      end

      # The previous entries plus what the file says. A different year on an
      # active ban corrects it; a pair that was lifted and returns is reopened.
      def merged(rows)
        @years.each do |card_id, year|
          own = rows.select { _1[:card_id] == card_id }
          active = own.find { _1[:lifted_year].nil? }
          reopened = own.find { _1[:banned_year] == year && _1[:lifted_year] }
          next if active && active[:banned_year] == year

          if reopened
            rows.delete(active) if active
            reopened[:lifted_year] = nil
          elsif active
            active[:banned_year] = year
          else
            rows << entry(card_id, year)
          end
        end
        rows
      end
  end
end
