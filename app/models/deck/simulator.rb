class Deck
  # Monte Carlo draws over one section of a set of lines. `lines` respond to
  # `card` and `quantity`. The section is expanded in card id order, so the same
  # contents, seed and sample count give the same result (SIM-01, AD-068).
  class Simulator
    Estimate = Data.define(:monte_carlo, :exact)
    # One capacity of the crypt draw: vampires of it on average, and the chance of at least one.
    Capacity = Data.define(:average, :average_exact, :chance, :chance_exact)
    NO_CAPACITY = Capacity.new(average: 0.0, average_exact: 0.0, chance: 0.0, chance_exact: 0.0)
    CRYPT_DRAW = 4

    def initialize(lines, seed:, samples:)
      @lines = lines.to_a
      @seed = seed
      @samples = samples
    end

    def draw_probability(section:, card_ids:, at_least:, draws:)
      cards = population(section) { card_ids.include?(_1.id) }
      random = Random.new(@seed)
      hits = @samples.times.count { cards.sample(draws, random:).count(true) >= at_least }

      Estimate.new(monte_carlo: hits.fdiv(@samples),
                   exact: Hypergeometric.at_least(population: cards.size, successes: cards.count(true), draws:, at_least:))
    end

    # { capacity => Capacity } of the opening crypt draw, smallest first; a card
    # without capacity is under nil, last (SIM-06, SIM-18). The crypt needs 4 cards.
    def crypt_capacity_distribution
      cards = population("crypt", &:capacity)
      copies = cards.tally
      drawn = Hash.new(0)
      present = Hash.new(0)
      random = Random.new(@seed)

      @samples.times do
        cards.sample(CRYPT_DRAW, random:).tally.each do |capacity, count|
          drawn[capacity] += count
          present[capacity] += 1
        end
      end

      copies.keys.sort_by { [ _1 ? 0 : 1, _1.to_i ] }.to_h do |capacity|
        [ capacity, Capacity.new(
          average: drawn[capacity].fdiv(@samples), average_exact: (CRYPT_DRAW * copies[capacity]).fdiv(cards.size),
          chance: present[capacity].fdiv(@samples),
          chance_exact: Hypergeometric.at_least(population: cards.size, successes: copies[capacity], draws: CRYPT_DRAW, at_least: 1)) ]
      end
    end

    private

    def population(section)
      @lines.select { _1.card.kind == section }.sort_by { _1.card.id }.flat_map { [ yield(_1.card) ] * _1.quantity }
    end
  end
end
