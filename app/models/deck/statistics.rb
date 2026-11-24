class Deck
  # Crypt and library composition of a set of lines (DECK-11, DECK-12). `lines`
  # responds to `card` and `quantity`; pass `Deck#lines` to avoid N+1 queries.
  # A card with several clans, types or required disciplines counts its copies
  # in each bucket, so bucket sums may exceed the section total.
  class Statistics
    Crypt = Data.define(:total, :capacity_min, :capacity_max, :capacity_average, :clans, :groups)
    Library = Data.define(:total, :types, :disciplines)

    def initialize(lines)
      @crypt_lines, @library_lines = lines.to_a.partition { _1.card.crypt? }
    end

    def crypt
      @crypt ||= begin
        sized = @crypt_lines.select { _1.card.capacity }
        capacities = sized.map { _1.card.capacity }
        copies = sized.sum(&:quantity)

        Crypt.new(
          total: @crypt_lines.sum(&:quantity),
          capacity_min: capacities.min,
          capacity_max: capacities.max,
          capacity_average: copies.zero? ? nil : (sized.sum { _1.card.capacity * _1.quantity }.fdiv(copies)).round(2),
          clans: tally(@crypt_lines) { |card| card.clans.map(&:name) },
          groups: tally(@crypt_lines) { |card| [ card.crypt_group ].compact }
        )
      end
    end

    def library
      @library ||= Library.new(
        total: @library_lines.sum(&:quantity),
        types: tally(@library_lines) { |card| card.card_types.map(&:name) },
        disciplines: tally(@library_lines) do |card|
          names = card.card_discipline_requirements.map { _1.discipline.name }.uniq
          names.empty? ? [ :none ] : names
        end
      )
    end

    private

    # { bucket => copies }, sorted by copies desc, then bucket name.
    def tally(lines)
      counts = Hash.new(0)
      lines.each { |line| yield(line.card).uniq.each { counts[_1] += line.quantity } }
      counts.sort_by { |bucket, count| [ -count, bucket.to_s ] }.to_h
    end
  end
end
