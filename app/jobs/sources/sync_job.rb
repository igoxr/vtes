module Sources
  # The daily synchronization, scheduled in production only (SRC-22, config/recurring.yml).
  # Each source gets its own run and a failure does not stop the next ones (SRC-11);
  # the missing card images are copied at the end (SRC-21, AD-062).
  class SyncJob < ApplicationJob
    CATALOG = "vekn_cards"
    IMPORTERS = { CATALOG => Catalog::Importer, "krcg_vtes" => KrcgCardsImporter, "krcg_twda" => Twda::Importer }.freeze

    # One import at a time, however many times it is asked for (ING-38).
    limits_concurrency to: 1, key: "sources_sync", duration: 2.hours, on_conflict: :discard

    def perform
      started_at = Time.current
      IMPORTERS.each { |slug, importer| sync(slug, importer) }
      copy_images(since: started_at)
      Knowledge::SyncJob.perform_later(chained: true)
    end

    private
      def sync(slug, importer)
        file = downloader.fetch(Source::REGISTRY.fetch(slug)[:url])
        file_hash = ImportRun.digest(file.path)
        if unchanged?(slug, file_hash)
          record(slug, "skipped", I18n.t("import_runs.unchanged"), file_hash:)
        else
          ImportRun.track(source: slug, trigger: "scheduled", path: file.path) { importer.new(file.path).call }
        end
      rescue DownloadError => error
        record(slug, "failed", I18n.t("import_runs.download_failed", error: error.message))
      rescue StandardError => error
        Rails.logger.error("Sources::SyncJob #{slug}: #{error.full_message(highlight: false)}")
      ensure
        file&.close!
      end

      def downloader = Rails.configuration.x.sources.downloader || Downloader.new

      def record(slug, status, message, file_hash: nil)
        ImportRun.record!(source: slug, trigger: "scheduled", status:, message:, file_hash:)
      end

      # Same hash as the last imported file (SRC-10), unless the file depends on the
      # catalog and the catalog was imported since (SRC-20). Read from the runs, so a
      # reimport that failed is tried again on the next synchronization.
      def unchanged?(slug, file_hash)
        last = succeeded_runs(slug).order(:finished_at).last
        return false unless last && last.file_hash == file_hash

        slug == CATALOG || !succeeded_runs(CATALOG).where("finished_at > ?", last.started_at).exists?
      end

      def succeeded_runs(slug) = ImportRun.succeeded.where(source: Source.fetch(slug))

      # Failed copies become warnings of this synchronization's catalog run; its status stays.
      def copy_images(since:)
        warnings = image_failures.map { I18n.t("catalog.card_images.failure", failure: _1) }
        return if warnings.empty?

        run = ImportRun.scheduled.where(source: Source.fetch(CATALOG), submitted_at: since..).order(:id).last
        return Rails.logger.warn(warnings.join("\n")) unless run

        run.update!(messages_text: [ run.messages_text, *warnings ].compact_blank.join("\n"))
      end

      def image_failures
        http = Rails.configuration.x.sources.image_http || Catalog::CardImageDownload::Http.new
        Catalog::CardImageDownload.new(http:).call(Card.active).failures
      rescue StandardError => error
        [ "#{error.class}: #{error.message}" ]
      end
  end
end
