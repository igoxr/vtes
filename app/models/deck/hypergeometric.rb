class Deck
  # Exact chance of drawing at least k marked cards in n draws without replacement (SIM-02).
  module Hypergeometric
    def self.at_least(population:, successes:, draws:, at_least:)
      ways = (at_least..[ draws, successes ].min).sum(0) do |hits|
        combinations(successes, hits) * combinations(population - successes, draws - hits)
      end
      ways.fdiv(combinations(population, draws))
    end

    def self.combinations(n, k)
      return 0 if k.negative? || k > n

      (1..k).reduce(1) { |total, i| total * (n - k + i) / i }
    end
    private_class_method :combinations
  end
end
