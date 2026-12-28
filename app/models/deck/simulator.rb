class Deck
  # Monte Carlo draws over one section of a set of lines. `lines` respond to
  # `card` and `quantity`. The section is expanded in card id order, so the same
  # contents, seed and sample count give the same result (SIM-01, AD-068).
  class Simulator
    Estimate = Data.define(:monte_carlo, :exact)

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

    private

    def population(section)
      @lines.select { _1.card.kind == section }.sort_by { _1.card.id }.flat_map { [ yield(_1.card) ] * _1.quantity }
    end
  end
end
