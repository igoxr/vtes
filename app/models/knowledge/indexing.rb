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
        Submission.create!(import_run: run, document_key: KEY)
      rescue ActiveRecord::RecordNotUnique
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
      counts += Ingestion::DOCUMENTS.keys.map { |key| [ key, sync.call(Ingestion.scope(key), published(key), &heartbeat) ] }
      counts.flat_map { |name, values| values.map { |count, value| [ "#{name}_#{count}", value ] } }.to_h
    end

    def self.published(document_key)
      Ingestion.scope(document_key).current.order(:id).map do |chunk|
        Item.new(**chunk.attributes.symbolize_keys.slice(*Item.members))
      end
    end
    private_class_method :published
  end
end
