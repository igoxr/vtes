module Evaluation
  # Recall@K, Precision@K, MRR and NDCG@K of the hybrid search, per category.
  # It reports and never judges: a missed target fails nothing (EVAL-02).
  class Retrieval
    Metrics = Data.define(:entries, :recall, :precision, :mrr, :ndcg)
    Report = Data.define(:k, :categories, :degraded)

    OFFICIAL_CATEGORIES = %w[rules tournament conduct].freeze

    def self.call(entries, k: Knowledge::Settings.current.search_k, adapter: Ai::Embeddings.current)
      new(k:, adapter:).call(entries)
    end

    def initialize(k:, adapter:)
      @k = k
      @adapter = adapter
      @degraded = 0
    end

    def call(entries)
      categories = entries.group_by(&:category).transform_values do |group|
        scores = group.map { score(_1) }
        Metrics.new(entries: group.size, **%i[recall precision mrr ndcg].index_with { |key| scores.sum { _1[key] } / scores.size })
      end
      Report.new(k: @k, categories:, degraded: @degraded)
    end

    private
      def score(entry)
        result = ::Retrieval::HybridSearch.new(
          entry.question, k: @k, adapter: @adapter, include_twda: entry.category == "twda",
          intent: OFFICIAL_CATEGORIES.include?(entry.category) ? :rules : :general
        ).call
        @degraded += 1 if result.degraded?

        references = result.hits.map { _1.chunk.reference }
        # The sources each position matches, counting a source only the first time it shows up.
        seen = []
        gains = references.map do |reference|
          fresh = entry.expected_sources.find { !seen.include?(_1) && matches?(reference, _1) }
          seen << fresh if fresh
          fresh ? 1 : 0
        end
        relevant = references.count { |reference| entry.expected_sources.any? { matches?(reference, _1) } }
        first = gains.index(1)
        ideal = [ entry.expected_sources.size, @k ].min

        { recall: seen.size.fdiv(entry.expected_sources.size),
          precision: relevant.fdiv(@k),
          mrr: first ? 1.0 / (first + 1) : 0.0,
          ndcg: dcg(gains) / dcg([ 1 ] * ideal) }
      end

      def matches?(reference, source)
        reference == source || reference.start_with?("#{source}:", "#{source}/")
      end

      def dcg(gains) = gains.each_with_index.sum { |gain, index| gain / Math.log2(index + 2) }
  end
end
