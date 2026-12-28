module Retrieval
  class InvalidQuery < ArgumentError; end

  # The one ranked list the assistant reads: vector, full-text and structured
  # matches over the published chunks of the configured model (KNW-03, KNW-05).
  class HybridSearch
    Hit = Data.define(:chunk, :score, :ranks) do
      # What an answer says about where the passage came from (ING-25).
      def citation
        official = OFFICIAL_LEVELS.include?(chunk.source.reliability_level)
        chunk.metadata.symbolize_keys.slice(:author, :year, :note, :url)
             .merge(title: chunk.metadata["document"] || chunk.title, official:, label: ("não oficial" unless official))
      end
    end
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
      embedding = query_embedding
      fused = fuse(scope, embedding)
      if @intent == :rules
        # Official text comes before anything else (KNW-06), so it gets candidates
        # of its own: many decks ahead of it must not push it out.
        official = fuse(scope.where(source_id: official_source_ids), embedding)
        keys = official.to_set(&:key)
        fused = official + fused.reject { keys.include?(_1.key) }
      end
      chunks = Knowledge::Chunk.includes(:source).where(id: fused.map(&:key)).index_by(&:id)
      hits = fused.map { Hit.new(chunk: chunks.fetch(_1.key), score: _1.score, ranks: _1.ranks) }

      Result.new(hits: hits.first(@k), degraded: embedding.nil? || !scope.exists?)
    end

    private
      def validate!
        raise InvalidQuery, "consulta vazia" if @query.empty?
        raise InvalidQuery, "consulta longa demais" if @query.length > @settings.query_max_chars
      end

      def scope
        relation = Knowledge::Chunk.current.embedded_with(@adapter.model, @adapter.dimensions)
                                   .where.not(source_id: Source.where(retired: true).select(:id))
        @include_twda ? relation : relation.where.not(kind: "twda_deck")
      end

      def query_embedding
        @adapter.embed_query(@query)
      rescue Ai::Embeddings::Error => error
        Rails.logger.warn("busca sem vetores: #{error.message}")
        nil
      end

      def fuse(relation, embedding)
        Fusion.call({ vector: vector_ids(relation, embedding), lexical: lexical_ids(relation),
                      structured: structured_ids(relation) }, k: @settings.rrf_k)
      end

      def vector_ids(relation, embedding)
        return [] unless embedding

        relation.nearest_neighbors(:embedding, embedding, distance: "cosine").limit(@settings.candidates).map(&:id)
      end

      # Any of the words, ranked by how many and how close.
      def lexical_ids(relation)
        tsquery = Knowledge::Chunk.sanitize_sql([ "replace(plainto_tsquery('english', ?)::text, '&', '|')::tsquery", @query ])
        relation.where("search @@ #{tsquery}")
                .order(Arel.sql("ts_rank_cd(search, #{tsquery}) DESC"), :id)
                .limit(@settings.candidates).pluck(:id)
      end

      # What the query names outright: a card (its text, then its rulings) or a section number.
      def structured_ids(relation)
        (card_ids(relation) + section_ids(relation)).first(@settings.candidates)
      end

      def official_source_ids = Source.where(reliability_level: OFFICIAL_LEVELS).select(:id)

      def card_ids(relation)
        named = Card.active
                    .where("length(cards.name) >= ? AND position(lower(unaccent(cards.name)) in lower(unaccent(?))) > 0",
                           MIN_NAME_LENGTH, @query)
                    .order(Arel.sql("length(cards.name) DESC"), :id).limit(@settings.candidates).pluck(:id)
        return [] if named.empty?

        found = relation.where(kind: %w[card ruling]).where("(metadata->>'card_id')::bigint IN (?)", named)
                     .pluck(:id, :kind, Arel.sql("(metadata->>'card_id')::bigint"))
        found.sort_by { |id, kind, card_id| [ named.index(card_id), kind == "card" ? 0 : 1, id ] }.map(&:first)
      end

      def section_ids(relation)
        @query.scan(/\b\d+(?:\.\d+)+\b|(?<=section )\d+\b/i).flat_map do |number|
          # The number heads the section's own title, not one of its parents'.
          relation.where(kind: "document", source_id: official_source_ids).where("section ~ ?", "(^|> )#{Regexp.escape(number)}\\.?\\s[^>]*$")
               .order(:id).pluck(:id)
        end
      end
  end
end
