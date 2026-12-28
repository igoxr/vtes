module Retrieval
  # Reciprocal Rank Fusion: each list gives 1/(k + position) to what it ranks (KNW-05).
  module Fusion
    Fused = Data.define(:key, :score, :ranks)

    # +lists+ is { name => [ keys, best first ] }.
    def self.call(lists, k:)
      ranks = Hash.new { |hash, key| hash[key] = {} }
      lists.each do |name, keys|
        keys.each_with_index { |key, index| ranks[key][name] ||= index + 1 }
      end

      ranks.map { |key, positions| Fused.new(key:, score: positions.values.sum { 1.0 / (k + _1) }, ranks: positions) }
           .sort_by { [ -_1.score, _1.key ] }
    end
  end
end
