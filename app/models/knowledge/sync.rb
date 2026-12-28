module Knowledge
  # Brings one set of chunks up to date with its items. New rows are staged as
  # pending, batch by batch, and published in one transaction, so a failure leaves
  # the published set as it was and the next run reuses what was already embedded.
  # A published row is never rewritten or deleted (KNW-04).
  class Sync
    def initialize(adapter: Ai::Embeddings.current, settings: Knowledge::Settings.current)
      @adapter = adapter
      @batch_size = settings.embedding_batch_size
    end

    # +scope+ holds every chunk of the set +items+ replaces. The block runs after each
    # batch and is told whether another one follows.
    def call(scope, items)
      published = scope.current.index_by(&:reference)
      unchanged, changed = items.partition { same?(published[_1.reference], _1) }
      staged = scope.pending.embedded_with(@adapter.model, @adapter.dimensions).index_by { [ _1.reference, _1.content_hash ] }
      missing = changed.reject { staged.key?([ _1.reference, _1.content_hash ]) }

      batches = missing.each_slice(@batch_size).to_a
      batches.each_with_index do |batch, index|
        stage(batch)
        yield index < batches.size - 1 if block_given?
      end

      publish(scope, published, items, unchanged, changed)
      { "embedded" => missing.size, "published" => changed.size, "unchanged" => unchanged.size,
        "retired" => (published.keys - items.map(&:reference)).size }
    end

    # Whether publishing +items+ would change what +scope+ publishes.
    def pending?(scope, items)
      published = scope.current.index_by(&:reference)
      items.any? { !same?(published[_1.reference], _1) } || (published.keys - items.map(&:reference)).any?
    end

    private
      def same?(chunk, item)
        chunk && chunk.content_hash == item.content_hash && chunk.embedding_model == @adapter.model &&
          chunk.embedding_dimensions == @adapter.dimensions
      end

      def stage(batch)
        vectors = @adapter.embed_documents(batch.map { "#{_1.title}\n#{_1.content}" })
        Chunk.transaction do
          batch.zip(vectors).each do |item, vector|
            Chunk.create!(**item.to_h, content_hash: item.content_hash, embedding: vector, pending: true,
                          embedding_model: @adapter.model, embedding_dimensions: @adapter.dimensions)
          end
        end
      end

      def publish(scope, published, items, unchanged, changed)
        Chunk.transaction do
          # A new edition keeps the text of most sections: they take its version and date.
          unchanged.each do |item|
            published[item.reference].update!(item.to_h.slice(:title, :section, :language, :document_version, :collected_at, :metadata))
          end

          retired = published.keys - items.map(&:reference) + changed.map(&:reference)
          scope.current.where(reference: retired).update_all(current: false, updated_at: Time.current)

          staged = scope.pending.embedded_with(@adapter.model, @adapter.dimensions).index_by { [ _1.reference, _1.content_hash ] }
          versions = scope.where(pending: false, reference: changed.map(&:reference)).group(:reference).maximum(:version)
          changed.each do |item|
            staged.fetch([ item.reference, item.content_hash ]).update!(
              **item.to_h.slice(:title, :section, :language, :document_version, :collected_at, :metadata),
              current: true, pending: false, version: versions.fetch(item.reference, 0) + 1
            )
          end

          scope.pending.delete_all
        end
      end
  end
end
