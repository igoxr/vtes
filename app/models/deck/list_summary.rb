class Deck
  # The numbers and the filter of a deck detail (LAY-22, LAY-23, AD-048): totals count every
  # line; card attributes come from Deck::Statistics over the lines that resolve.
  class ListSummary
    # What the summaries read from each card, so a page preloads it once.
    CARD_INCLUDES = [ :clans, :card_types, { card_disciplines: :discipline }, { card_discipline_requirements: :discipline } ].freeze
    BASE_DISCIPLINES = 3

    Crypt = Data.define(:total, :unique, :unique_share, :capacity_min, :capacity_max, :capacity_average,
                        :groups, :clans, :base_disciplines)

    def initialize(entries)
      @entries = entries
      @statistics = Deck::Statistics.new(entries.select(&:card))
    end

    def section(kind) = @entries.select { _1.kind == kind }

    def crypt
      @crypt ||= begin
        lines = section("crypt")
        stats = @statistics.crypt
        total = lines.sum(&:quantity)
        unique = lines.map { _1.card&.id || _1.name }.uniq.size

        Crypt.new(total:, unique:, unique_share: share(unique, total),
                  capacity_min: stats.capacity_min, capacity_max: stats.capacity_max, capacity_average: stats.capacity_average,
                  groups: stats.groups.keys.sort, clans: stats.clans.keys, base_disciplines: base_disciplines(lines))
      end
    end

    # { kind => entries }. `q` matches a name or a type, ignoring accents and case; `type`
    # narrows the library only.
    def filter(q: nil, type: nil)
      query = fold(q)

      %w[crypt library].to_h do |kind|
        lines = section(kind)
        lines = lines.select { |entry| [ entry.name, *entry.types ].any? { fold(_1).include?(query) } } if query.present?
        lines = lines.select { _1.types.include?(type) } if type.present? && kind == "library"
        [ kind, lines ]
      end
    end

    private

    # The disciplines with most copies, at any level, ties by abbreviation.
    def base_disciplines(lines)
      copies = Hash.new(0)
      lines.select(&:card).each do |line|
        line.card.card_disciplines.map(&:discipline).uniq.each { copies[_1] += line.quantity }
      end
      copies.sort_by { |discipline, count| [ -count, discipline.abbrev ] }.first(BASE_DISCIPLINES).map(&:first)
    end

    def share(part, total) = total.zero? ? nil : (part * 100.0 / total).round(1)

    def fold(text) = I18n.transliterate(text.to_s).downcase.strip
  end
end
