class Deck
  # The numbers and the filter of a deck detail (LAY-22, LAY-23, AD-048): totals count every
  # line; card attributes come from Deck::Statistics over the lines that resolve.
  class ListSummary
    # What the summaries read from each card, so a page preloads it once.
    CARD_INCLUDES = [ :clans, :card_types, { card_disciplines: :discipline }, { card_discipline_requirements: :discipline } ].freeze
    BASE_DISCIPLINES = 3

    Crypt = Data.define(:total, :unique, :unique_share, :capacity_min, :capacity_max, :capacity_average,
                        :groups, :clans, :base_disciplines)
    # distribution, main_focus and support rows are [type, copies, percent of the library].
    Library = Data.define(:total, :distinct, :categories, :distribution, :main_focus, :support)
    # One type's box of the grouped mode.
    Group = Data.define(:type, :copies, :share, :lines)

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

    def library
      @library ||= begin
        lines = section("library")
        total = lines.sum(&:quantity)
        distribution = type_copies(lines).sort_by { |type, copies| [ -copies, type ] }
          .map { |type, copies| [ type, copies, share(copies, total) ] }

        Library.new(total:, distinct: lines.map { _1.card&.id || _1.name }.uniq.size, categories: distribution.size,
                    distribution:, main_focus: distribution.first, support: distribution[1, 2].to_a)
      end
    end

    # The library lines in boxes, one line per card: a card with several types sits in the box of
    # its first one (Q17), or in the box of the type that narrows the list. Boxes follow the
    # distribution; a line without type has a box without name.
    def groups(lines, type: nil)
      order = library.distribution.map(&:first)

      lines.group_by { type.presence || _1.types.first }
           .sort_by { |name, _| order.index(name) || order.size }
           .map do |name, boxed|
             copies = boxed.sum(&:quantity)
             Group.new(type: name, copies:, share: share(copies, library.total), lines: boxed)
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

    # Each copy counts in each of its types: the catalog's for a resolved line
    # (Deck::Statistics), the source's for the others.
    def type_copies(lines)
      lines.reject(&:card).each_with_object(@statistics.library.types.dup) do |line, copies|
        line.types.uniq.each { copies[_1] = copies.fetch(_1, 0) + line.quantity }
      end
    end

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
