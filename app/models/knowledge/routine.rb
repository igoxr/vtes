module Knowledge
  # Keeps the index up to date with the source folder and the database (AD-078).
  class Routine
    Report = Data.define(:busy, :runs, :refused, :unlisted)

    def initialize(trigger:, chained: false, settings: Knowledge::Settings.current)
      @trigger = trigger
      @chained = chained
      @settings = settings
    end

    def call
      @runs = []
      manifest = Manifest.load(SyncSettings.current.sources_path)
      manifest.entries.each { ingest(_1) }
      Report.new(busy: false, runs: @runs.map(&:reload), refused: manifest.refused, unlisted: manifest.unlisted)
    end

    private
      def ingest(entry)
        return unless entry.file.file?

        ingestion = Ingestion.new(entry.id, entry:, settings: @settings)
        source = ingestion.source
        fingerprint = fingerprint(entry)
        return if unchanged?(source, fingerprint)

        track(source:, key: entry.id, fingerprint:) do |heartbeat|
          content = File.binread(entry.file).force_encoding(Encoding::UTF_8)
          Sync.new(settings: @settings).call(Ingestion.scope(entry.id), ingestion.items(content), &heartbeat)
        end
      end

      # What a run depends on: the file, its entry and the model that embeds it.
      def fingerprint(entry)
        adapter = Ai::Embeddings.current
        Digest::SHA256.hexdigest([ Digest::SHA256.file(entry.file).hexdigest, entry.declared, adapter.model,
                                   adapter.dimensions ].to_json)
      end

      def unchanged?(source, fingerprint)
        ImportRun.succeeded.where(source:).order(:finished_at, :id).last&.file_hash == fingerprint
      end

      # One run for one set of chunks; the block receives what Sync calls after each batch.
      def track(source:, key:, fingerprint: nil)
        run = ImportRun.create!(source:, trigger: @trigger, status: "queued", file_hash: fingerprint,
                                submitted_at: Time.current)
        @runs << run
        submission = Submission.claim!(import_run: run, document_key: key)
        run.start!
        counts = yield(->(*) { submission.touch })
        run.finish!(Result.new(counts:))
      rescue Ingestion::Refused => error
        run.fail!(error.problem)
      rescue Ai::Embeddings::Error => error
        Rails.logger.error("ImportRun #{run.id}: #{error.message}")
        run.fail!(:knowledge_embedding_failed)
      rescue StandardError => error
        Rails.logger.error("ImportRun #{run.id}: #{error.full_message(highlight: false)}")
        run.fail!(:unexpected_source_error)
      end
  end
end
