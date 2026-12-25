class User
  # Style profile of one owner (STY-01..05): the copies of every line of every
  # deck the user owns, read on demand and summed into Deck::Statistics. Clans
  # are crypt buckets, types and required disciplines are library buckets
  # (`:none` = no requirement). Nothing is cached or written (STY-05, STY-13).
  class StyleProfile
    # The player's signature (LAY-93): the clans with the most copies (all that tie), the two types and the three
    # disciplines with the most copies, never counting "no discipline"; a part without data is empty.
    Signature = Data.define(:clans, :types, :disciplines) do
      def empty? = clans.empty? && types.empty? && disciplines.empty?
    end

    SECTIONS = { "clan" => :crypt, "type" => :library, "discipline" => :library }.freeze

    def initialize(user)
      lines = DeckCard.where(deck_id: user.decks.select(:id))
        .includes(card: [ :clans, :card_types, { card_discipline_requirements: :discipline } ])
      @statistics = Deck::Statistics.new(lines)
    end

    # No copy in any section (STY-04); empty decks never reach a denominator.
    def empty?
      crypt_total.zero? && library_total.zero?
    end

    def crypt_total
      @statistics.crypt.total
    end

    def library_total
      @statistics.library.total
    end

    def capacity_average
      @statistics.crypt.capacity_average
    end

    # { "clan" | "type" | "discipline" => { bucket => copies } }, only the
    # dimensions with a bucket, buckets by copies desc then name.
    def dimensions
      @dimensions ||= {
        "clan" => @statistics.crypt.clans,
        "type" => @statistics.library.types,
        "discipline" => @statistics.library.disciplines
      }.reject { |_, buckets| buckets.empty? }
    end

    def signature
      clans = dimensions.fetch("clan", {})
      top = clans.values.max

      Signature.new(clans: clans.select { |_, copies| copies == top }.keys,
                    types: dimensions.fetch("type", {}).keys.first(2),
                    disciplines: dimensions.fetch("discipline", {}).keys.reject { _1 == :none }.first(3))
    end

    # Copies of the bucket over the total of its section (STY-02). A card with
    # several buckets counts in each, so the shares may add up past 1.
    def share(dimension, bucket)
      total = SECTIONS.fetch(dimension) == :crypt ? crypt_total : library_total
      return Rational(0) if total.zero?

      Rational(dimensions.dig(dimension, bucket) || 0, total)
    end
  end
end
