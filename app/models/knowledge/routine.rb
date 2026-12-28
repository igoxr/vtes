module Knowledge
  # Keeps the index up to date with the source folder and the database (AD-078).
  class Routine
    Report = Data.define(:busy, :runs, :refused, :unlisted)

    # Refusals that only a new file or entry can lift: the same one is not recorded twice.
    REFUSALS = %i[knowledge_file_unreadable knowledge_file_too_large knowledge_no_sections knowledge_truncated].freeze

    def initialize(trigger:, chained: false, settings: Knowledge::Settings.current, sync_settings: SyncSettings.current)
      @trigger = trigger
      @chained = chained
      @settings = settings
      @sync_settings = sync_settings
    end

    def call
      @runs = []
      manifest = Manifest.load(@sync_settings.sources_path)
      manifest.entries.each { ingest(_1) }
      Report.new(busy: false, runs: @runs.map(&:reload), refused: manifest.refused, unlisted: manifest.unlisted)
    end

    private
      def ingest(entry)
        return unless entry.file.file?

        ingestion = Ingestion.new(entry.id, entry:, settings: @settings)
        source = ingestion.source
        fingerprint = fingerprint(entry)
        return if unchanged?(source, fingerprint) || refused_before?(source, fingerprint)

        track(source:, key: entry.id, fingerprint:) do |heartbeat|
          content = read(entry.file)
          Sync.new(settings: @settings).call(Ingestion.scope(entry.id), ingestion.items(content), &heartbeat)
        end
      end

      # What a run depends on: the file, its entry and the model that embeds it.
      def fingerprint(entry)
        adapter = Ai::Embeddings.current
        content = entry.file.readable? ? Digest::SHA256.file(entry.file).hexdigest : "unreadable"
        limit = @sync_settings.max_file_bytes
        Digest::SHA256.hexdigest([ content, [ entry.file.size, limit ].min == limit, entry.declared, adapter.model,
                                   adapter.dimensions ].to_json)
      end

      def unchanged?(source, fingerprint)
        ImportRun.succeeded.where(source:).order(:finished_at, :id).last&.file_hash == fingerprint
      end

      def refused_before?(source, fingerprint)
        last = ImportRun.where(source:).where.not(status: "skipped").order(:id).last
        !!last&.failed? && last.file_hash == fingerprint &&
          REFUSALS.any? { last.messages_text == I18n.t("import_runs.problems.#{_1}") }
      end

      def read(file)
        raise Ingestion::Refused, :knowledge_file_too_large if file.size > @sync_settings.max_file_bytes

        Ingestion.read(file)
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
