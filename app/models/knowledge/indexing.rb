module Knowledge
  # Indexes everything that lives in the database, and embeds the published
  # documents again when the model changed (AD-071).
  module Indexing
    KEY = "corpus".freeze

    def self.submit
      ImportRun.fail_stale!
      run = ImportRun.create!(source: Source.fetch("knowledge_index"), trigger: "cli", status: "queued",
                              submitted_at: Time.current)
      begin
        Submission.claim!(import_run: run, document_key: KEY)
      rescue Submission::Busy
        run.fail!(:knowledge_in_progress)
        return run
      end
      Knowledge.enqueue(IndexJob, run)
      run.reload
    end

    def self.call(&heartbeat)
      sync = Sync.new
      corpus = Corpus.new
      counts = Corpus::KINDS.map { |kind| [ kind, sync.call(Corpus.scope(kind), corpus.items(kind), &heartbeat) ] }
      counts += document_keys.map { |key| [ key, sync.call(Ingestion.scope(key), published(key), &heartbeat) ] }
      counts.flat_map { |name, values| values.map { |count, value| [ "#{name}_#{count}", value ] } }.to_h
    end

    # Whether indexing would change anything: a kind of the database, or a
    # published document that was embedded with another model.
    def self.pending?(sync = Sync.new)
      corpus = Corpus.new
      Corpus::KINDS.any? { sync.pending?(Corpus.scope(_1), corpus.items(_1)) } ||
        document_keys.any? { sync.pending?(Ingestion.scope(_1), published(_1)) }
    end

    def self.document_keys
      Ingestion::DOCUMENTS.keys | Chunk.document.current.distinct.order(:document_key).pluck(:document_key)
    end

    def self.published(document_key)
      Ingestion.scope(document_key).current.order(:id).map do |chunk|
        Item.new(**chunk.attributes.symbolize_keys.slice(*Item.members))
      end
    end
    private_class_method :published, :document_keys
  end
end
