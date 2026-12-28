module Knowledge
  # Keeps the index up to date with the source folder and the database (AD-078).
  class Routine
    Report = Data.define(:busy, :runs, :refused, :unlisted)

    # Refusals that only a new file or entry can lift: the same one is not recorded twice.
    LOCK = "hashtext('knowledge_routine')".freeze
    # The execution used up its time, with batches still to embed (ING-18).
    Paused = Class.new(StandardError)

    REFUSALS = %i[knowledge_file_unreadable knowledge_file_too_large knowledge_no_sections knowledge_truncated].freeze

    # Probed from a process that does not hold the lock, as the web process.
    def self.running?
      ActiveRecord::Base.with_connection do |connection|
        next true unless connection.select_value("SELECT pg_try_advisory_lock(#{LOCK})")

        connection.select_value("SELECT pg_advisory_unlock(#{LOCK})")
        false
      end
    end

    # What a run depends on: the file, its entry, the size limit and the model
    # that embeds it. The status page compares it with the last succeeded run.
    def self.fingerprint(entry, sync_settings)
      adapter = Ai::Embeddings.current
      content = entry.file.readable? ? Digest::SHA256.file(entry.file).hexdigest : "unreadable"
      Digest::SHA256.hexdigest([ content, entry.file.size > sync_settings.max_file_bytes, entry.declared, adapter.model,
                                 adapter.dimensions ].to_json)
    end

    def initialize(trigger:, chained: false, settings: Knowledge::Settings.current, sync_settings: SyncSettings.current,
                   clock: -> { Process.clock_gettime(Process::CLOCK_MONOTONIC) })
      @clock = clock
      @trigger = trigger
      @chained = chained
      @settings = settings
      @sync_settings = sync_settings
    end

    # One execution at a time (ING-21). The lock is of the database session, so
    # it goes away with a process that dies.
    def call
      ActiveRecord::Base.with_connection do |connection|
        next Report.new(busy: true, runs: [], refused: [], unlisted: []) unless
          connection.select_value("SELECT pg_try_advisory_lock(#{LOCK})")

        begin
          execute
        ensure
          connection.select_value("SELECT pg_advisory_unlock(#{LOCK})")
        end
      end
    end

    private
      def execute
        @runs = []
        @deadline = @clock.call + @sync_settings.budget_minutes * 60
        ImportRun.fail_stale!
        bootstrap
        manifest = Manifest.load(@sync_settings.sources_path)
        # Before any file, so a retired source is never searchable, and for every
        # entry, so it holds when the file is missing or refused (ING-10).
        manifest.entries.each { mark(_1) }
        manifest.entries.each { ingest(_1) unless over? }
        index unless over?
        Report.new(busy: false, runs: @runs.filter_map { ImportRun.find_by(id: _1.id) },
                   refused: manifest.refused, unlisted: manifest.unlisted)
      end

      # A rebuilt database has no cards, rulings or decks: ask for them (ING-38).
      # A chained execution never does, or a failing download would loop.
      def bootstrap
        return if @chained || @trigger != "scheduled"

        sources = Sources::SyncJob::IMPORTERS.keys.map { Source.fetch(_1) }
        imported = ImportRun.succeeded.where(source: sources).distinct.count(:source_id)
        return if imported == sources.size || ImportRun.running.where(source: sources).exists?

        Sources::SyncJob.perform_later
      end

      # Stopped by the provider or out of time: no other unit starts.
      def over? = @stopped || expired?

      def expired? = @clock.call >= @deadline

      def index
        return unless Indexing.pending?

        track(source: Source.fetch("knowledge_index"), key: Indexing::KEY) { |heartbeat| Indexing.call(&heartbeat) }
      end

      def mark(entry)
        source = Ingestion.new(entry.id, entry:, settings: @settings).source
        source.update!(retired: entry.retired) unless source.retired == entry.retired
      end

      def ingest(entry)
        return unless entry.file.file?

        ingestion = Ingestion.new(entry.id, entry:, settings: @settings)
        source = ingestion.source
        fingerprint = self.class.fingerprint(entry, @sync_settings)
        return if unchanged?(source, fingerprint) || refused_before?(source, fingerprint)

        track(source:, key: entry.id, fingerprint:) do |heartbeat|
          content = read(entry.file)
          Sync.new(settings: @settings).call(Ingestion.scope(entry.id), ingestion.items(content), &heartbeat)
        end
      end

      # Only the last run counts: after a refusal or a pause the file is run again,
      # even when it is back to what was published, to settle its state and leftovers.
      def unchanged?(source, fingerprint)
        last = ImportRun.where(source:).order(:id).last
        !!last&.succeeded? && last.file_hash == fingerprint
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
        # The touch keeps a long run from being taken as interrupted.
        counts = yield(lambda do |more = false|
          submission.touch
          raise Paused if more && expired?
        end)
        run.finish!(Result.new(counts:))
      rescue Submission::Busy
        # Another writer has this set: the next execution tries again.
        run.destroy!
      rescue Paused
        run.pause!
        @stopped = true
      rescue Ingestion::Refused => error
        run.fail!(error.problem)
      rescue Ai::Embeddings::Error => error
        Rails.logger.error("ImportRun #{run.id}: #{error.message}")
        run.fail!(:knowledge_embedding_failed)
        @stopped = true
      rescue StandardError => error
        Rails.logger.error("ImportRun #{run.id}: #{error.full_message(highlight: false)}")
        run.fail!(:unexpected_source_error)
      end
  end
end
