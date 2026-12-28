module Retrieval
  class InvalidQuery < ArgumentError; end

  # The one ranked list the assistant reads: vector, full-text and structured
  # matches over the published chunks of the configured model (KNW-03, KNW-05).
  class HybridSearch
    Hit = Data.define(:chunk, :score, :ranks)
    Result = Data.define(:hits, :degraded) do
      def degraded? = degraded
    end

    OFFICIAL_LEVELS = %w[L1 L2].freeze
    MIN_NAME_LENGTH = 4

    def initialize(query, intent: :general, include_twda: false, k: nil, adapter: Ai::Embeddings.current,
                   settings: Knowledge::Settings.current)
      @query = query.to_s.strip
      @intent = intent
      @include_twda = include_twda
      @adapter = adapter
      @settings = settings
      @k = k || settings.search_k
    end

    def call
      validate!
      vector, failed = vector_ids
      fused = Fusion.call({ vector:, lexical: lexical_ids, structured: structured_ids }, k: @settings.rrf_k)
      chunks = Knowledge::Chunk.includes(:source).where(id: fused.map(&:key)).index_by(&:id)
      hits = fused.map { Hit.new(chunk: chunks.fetch(_1.key), score: _1.score, ranks: _1.ranks) }
      # A stable partition: in a rules question official text comes before anything else (KNW-06).
      hits = hits.partition { OFFICIAL_LEVELS.include?(_1.chunk.source.reliability_level) }.flatten(1) if @intent == :rules

      Result.new(hits: hits.first(@k), degraded: failed || !scope.exists?)
    end

    private
      def validate!
        raise InvalidQuery, "consulta vazia" if @query.empty?
        raise InvalidQuery, "consulta longa demais" if @query.length > @settings.query_max_chars
      end

      def scope
        relation = Knowledge::Chunk.current.embedded_with(@adapter.model, @adapter.dimensions)
        @include_twda ? relation : relation.where.not(kind: "twda_deck")
      end

      def vector_ids
        embedding = @adapter.embed_query(@query)
        [ scope.nearest_neighbors(:embedding, embedding, distance: "cosine").limit(@settings.candidates).map(&:id), false ]
      rescue Ai::Embeddings::Error => error
        Rails.logger.warn("busca sem vetores: #{error.message}")
        [ [], true ]
      end

      # Any of the words, ranked by how many and how close.
      def lexical_ids
        tsquery = Knowledge::Chunk.sanitize_sql([ "replace(plainto_tsquery('english', ?)::text, '&', '|')::tsquery", @query ])
        scope.where("search @@ #{tsquery}")
             .order(Arel.sql("ts_rank_cd(search, #{tsquery}) DESC"), :id)
             .limit(@settings.candidates).pluck(:id)
      end

      # What the query names outright: a card (its text, then its rulings) or a section number.
      def structured_ids
        (card_ids + section_ids).first(@settings.candidates)
      end

      def card_ids
        named = Card.active
                    .where("length(cards.name) >= ? AND position(lower(unaccent(cards.name)) in lower(unaccent(?))) > 0",
                           MIN_NAME_LENGTH, @query)
                    .order(Arel.sql("length(cards.name) DESC"), :id).limit(@settings.candidates).pluck(:id)
        return [] if named.empty?

        found = scope.where(kind: %w[card ruling]).where("(metadata->>'card_id')::bigint IN (?)", named)
                     .pluck(:id, :kind, Arel.sql("(metadata->>'card_id')::bigint"))
        found.sort_by { |id, kind, card_id| [ named.index(card_id), kind == "card" ? 0 : 1, id ] }.map(&:first)
      end

      def section_ids
        @query.scan(/\b\d+(?:\.\d+)+\b|(?<=section )\d+\b/i).flat_map do |number|
          # The number heads the section's own title, not one of its parents'.
          scope.where(kind: "document").where("section ~ ?", "(^|> )#{Regexp.escape(number)}\\.?\\s[^>]*$")
               .order(:id).pluck(:id)
        end
      end
  end
end
