class Deck
  # Structural legality of a set of lines (DECK-07..10): crypt size, library
  # size and crypt groups. `lines` is any enumerable of objects responding to
  # `card` and `quantity` (deck lines or import preview lines). An illegal deck
  # is still a valid draft; this only reports which rules it breaks.
  class Legality
    CRYPT_MIN = 12
    LIBRARY_RANGE = 60..90
    ANY_GROUP = "ANY"

    # The crypt group rule (DECK-09) over concrete integer groups, in any order
    # and with repeats: one group, or two consecutive ones. No group is legal.
    def self.groups_legal?(groups)
      distinct = groups.uniq.sort
      distinct.size <= 1 || (distinct.size == 2 && distinct.last - distinct.first == 1)
    end

    def initialize(lines)
      @lines = lines.to_a
    end

    # Broken rules, in display order.
    def violations
      @violations ||= [].tap do |keys|
        keys << :crypt_too_small if crypt_total < CRYPT_MIN
        keys << :library_too_small if library_total < LIBRARY_RANGE.min
        keys << :library_too_large if library_total > LIBRARY_RANGE.max
        keys << :crypt_groups_invalid unless groups_legal?
      end
    end

    def legal?
      violations.empty?
    end

    # Concrete crypt groups, sorted. `ANY` is neutral (DKB-05) and left out.
    def crypt_groups
      @crypt_groups ||= crypt_lines.map { _1.card.crypt_group }
        .reject { _1.blank? || _1 == ANY_GROUP }.map(&:to_i).uniq.sort
    end

    # pt-BR text of each violation, with the counts that break the rule.
    def messages
      violations.map { I18n.t("decks.legality.#{_1}", **interpolations(_1)) }
    end

    def crypt_total
      crypt_lines.sum(&:quantity)
    end

    def library_total
      @lines.reject { _1.card.crypt? }.sum(&:quantity)
    end

    private

    def crypt_lines
      @lines.select { _1.card.crypt? }
    end

    def interpolations(key)
      case key
      when :crypt_too_small then { count: crypt_total, minimum: CRYPT_MIN }
      when :library_too_small then { count: library_total, minimum: LIBRARY_RANGE.min }
      when :library_too_large then { count: library_total, maximum: LIBRARY_RANGE.max }
      when :crypt_groups_invalid then { groups: crypt_groups.join(", ") }
      end
    end

    def groups_legal?
      self.class.groups_legal?(crypt_groups)
    end
  end
end
