require "test_helper"
require "fugit"

module Sources
  class SyncJobTest < ActiveSupport::TestCase
    VEKN, VTES, TWDA = %w[vekn_cards krcg_vtes krcg_twda].map { Source::REGISTRY.fetch(_1)[:url] }

    setup do
      @images = Dir.mktmpdir
      config = Rails.configuration.x
      @previous = [ config.card_images_dir, config.sources.downloader, config.sources.image_http ]
      Rails.configuration.x.card_images_dir = @images
      @files = {
        VEKN => File.binread(build_catalog_zip),
        VTES => Rails.root.join("test/fixtures/files/krcg/vtes.json").binread,
        TWDA => Rails.root.join("test/fixtures/files/twda_sample.json").binread
      }
    end

    teardown do
      FileUtils.remove_entry(@images)
      config = Rails.configuration.x
      config.card_images_dir, config.sources.downloader, config.sources.image_http = @previous
    end

    # Runs one synchronization and returns the runs it recorded, by source slug.
    def sync(files = @files, images: FakeImageHttp.new)
      Rails.configuration.x.sources.downloader = FakeDownloader.new(files)
      Rails.configuration.x.sources.image_http = images
      before = ImportRun.maximum(:id).to_i
      SyncJob.perform_now
      ImportRun.where("id > ?", before).order(:id).index_by { _1.source.slug }
    end

    def statuses(runs) = runs.transform_values(&:status)

    def all_statuses(vekn, vtes, twda) = { "vekn_cards" => vekn, "krcg_vtes" => vtes, "krcg_twda" => twda }

    def changed_catalog
      library = catalog_fixture_entries.fetch("vteslib.csv")
      assert_includes library, "+1 stealth."
      File.binread(build_catalog_zip("vteslib.csv" => library.sub("+1 stealth.", "+2 stealth.")))
    end

    def published
      [ Card, CardVersion, CardRuling, CardTranslation, Twda::Deck, Twda::DeckCard ].map do |model|
        model.order(:id).map(&:attributes)
      end
    end

    test "SRC-10 downloads the three sources and imports each one, in scheduled runs with the file hash" do
      runs = sync

      assert_equal all_statuses("succeeded", "succeeded", "succeeded"), statuses(runs), runs.values.map(&:messages_text).join
      assert_equal [ VEKN, VTES, TWDA ], Rails.configuration.x.sources.downloader.requested
      assert runs.values.all?(&:scheduled?)
      assert_equal @files.values_at(VEKN, VTES, TWDA).map { Digest::SHA256.hexdigest(_1) }, runs.values.map(&:file_hash)
      assert Card.any? && CardRuling.any? && Twda::Deck.any?
    end

    test "SRC-10 does not import a file whose hash equals the last imported one" do
      sync
      before = published

      runs = sync

      assert_equal all_statuses("skipped", "skipped", "skipped"), statuses(runs)
      assert_includes runs["krcg_twda"].messages_text, I18n.t("import_runs.unchanged")
      assert_not_nil runs["krcg_twda"].file_hash
      assert_equal before, published
    end

    test "SRC-10 imports only the source whose hash changed, comparing with the last imported file" do
      sync
      other = @files.merge(TWDA => "#{@files[TWDA]}\n")

      assert_equal all_statuses("skipped", "skipped", "succeeded"), statuses(sync(other))
      assert_equal all_statuses("skipped", "skipped", "succeeded"), statuses(sync), "going back is a change too"
    end

    test "SRC-11 a failed download records a failed run, keeps the data and lets the other sources run" do
      sync
      before = published

      runs = sync(@files.merge(VEKN => DownloadError.new("HTTP 503"), TWDA => DownloadError.new("tempo esgotado")))

      assert_equal all_statuses("failed", "skipped", "failed"), statuses(runs)
      assert_includes runs["vekn_cards"].messages_text, "HTTP 503"
      assert_not_nil runs["vekn_cards"].finished_at
      assert_equal before, published
    end

    test "SRC-11 an invalid file fails its run and leaves the published data and history unchanged" do
      sync
      before = published

      runs = sync({ VEKN => "not a zip", VTES => "{", TWDA => "[{}]" })

      assert_equal all_statuses("failed", "failed", "failed"), statuses(runs)
      assert runs.values.all? { _1.messages_text.present? }
      assert_equal before, published
    end

    test "SRC-11 an unexpected error in one source fails its run and the next ones still run" do
      broken = Object.new
      def broken.call = raise("boom")
      original = Catalog::Importer.method(:new)
      Catalog::Importer.define_singleton_method(:new) { |*| broken }
      begin
        runs = sync
      ensure
        Catalog::Importer.define_singleton_method(:new, original)
      end

      assert_equal "failed", runs["vekn_cards"].status
      assert_equal I18n.t("import_runs.problems.unexpected_source_error"), runs["vekn_cards"].messages_text.lines.first.chomp
      assert_equal %w[krcg_vtes krcg_twda], runs.keys.drop(1)
    end

    test "SRC-20 a catalog change reimports vtes.json and twda.json with unchanged hashes" do
      sync
      files = @files.merge(VEKN => changed_catalog)

      runs = sync(files)

      assert_equal all_statuses("succeeded", "succeeded", "succeeded"), statuses(runs), runs.values.map(&:messages_text).join
      assert_equal all_statuses("skipped", "skipped", "skipped"), statuses(sync(files))
    end

    test "SRC-20 a reimport that failed is tried again, derived from the recorded runs" do
      sync
      catalog = changed_catalog
      files = @files.merge(VEKN => catalog)
      failing = Object.new
      def failing.call = Twda::ImportResult.failure([ Twda::ImportError.new(key: :import_in_progress) ], [])
      original = Twda::Importer.method(:new)
      Twda::Importer.define_singleton_method(:new) { |*| failing }
      begin
        assert_equal all_statuses("succeeded", "succeeded", "failed"), statuses(sync(files))
      ensure
        Twda::Importer.define_singleton_method(:new, original)
      end

      assert_equal all_statuses("skipped", "skipped", "succeeded"), statuses(sync(files))
      assert_equal all_statuses("skipped", "skipped", "skipped"), statuses(sync(files))
    end

    test "SRC-20 a catalog imported by hand also makes the next synchronization reimport both" do
      sync
      Tempfile.create([ "vekn", ".zip" ], binmode: true) do |file|
        file.write(@files[VEKN])
        file.flush
        ImportRun.track(source: "vekn_cards", trigger: "cli", path: file.path) { Catalog::Importer.new(file.path).call }
      end

      assert_equal all_statuses("skipped", "succeeded", "succeeded"), statuses(sync)
    end

    test "SRC-21 copies the missing images of active cards and records each failure as a warning" do
      sync
      retired = Card.active.order(:id).last
      retired.update_columns(retired_at: Time.current)
      present, missing = Card.active.order(:id).first(2).map { Catalog::CardImage.file_name(_1) }
      FileUtils.rm_f(Dir.glob("#{@images}/*"))
      http = FakeImageHttp.new([ present ])

      runs = sync(images: http)

      assert_equal "skipped", runs["vekn_cards"].status
      assert File.exist?(File.join(@images, present))
      assert_includes runs["vekn_cards"].messages_text, I18n.t("import_runs.unchanged")
      assert_includes runs["vekn_cards"].messages_text, missing
      assert_equal Card.active.count - 1, runs["vekn_cards"].messages_text.scan("HTTP 404").size
      assert_not_includes http.requested, Catalog::CardImage.file_name(retired)
      assert_not_includes runs["krcg_twda"].messages_text, "HTTP 404"
    end

    test "SRC-21 a failed copy does not fail the run that imported the cards" do
      runs = sync

      assert_equal "succeeded", runs["vekn_cards"].status
      assert_includes runs["vekn_cards"].messages_text, "HTTP 404"
    end

    test "SRC-21 an images directory that cannot be written becomes a warning" do
      File.write(File.join(@images, "file"), "")
      Rails.configuration.x.card_images_dir = File.join(@images, "file", "dir")

      runs = sync

      assert_equal "succeeded", runs["vekn_cards"].status
      assert_match(/Errno::(ENOTDIR|EEXIST)/, runs["vekn_cards"].messages_text)
    end

    test "SRC-22 production schedules the synchronization once a day at 3h of São Paulo" do
      schedule = ActiveSupport::ConfigurationFile.parse(Rails.root.join("config/recurring.yml"))
      task = schedule.fetch("production").fetch("sources_sync")

      assert_equal SyncJob, task.fetch("class").constantize
      cron = Fugit.parse(task.fetch("schedule"))
      assert_instance_of Fugit::Cron, cron
      first = cron.next_time(Time.utc(2027, 1, 1, 12)).to_t
      assert_equal [ Time.utc(2027, 1, 2, 6), Time.utc(2027, 1, 3, 6) ], [ first.utc, cron.next_time(first).to_t.utc ]
    end

    test "SRC-12 development and test schedule nothing and tests use a fake downloader" do
      schedule = ActiveSupport::ConfigurationFile.parse(Rails.root.join("config/recurring.yml"))

      assert_equal [ "production" ], schedule.keys
      assert_empty SolidQueue::Configuration.new.send(:recurring_tasks)
      assert_kind_of FakeDownloader, @previous[1]
    end
  end
end
