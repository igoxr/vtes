require "test_helper"
require "open3"

class Knowledge::SyncJobTest < ActiveJob::TestCase
  include CatalogImportHelper
  include KnowledgeFolderHelper

  SOURCES = %w[vekn_cards krcg_vtes krcg_twda].freeze

  setup do
    @images = Dir.mktmpdir
    config = Rails.configuration.x
    @previous = [ config.card_images_dir, config.sources.downloader, config.sources.image_http ]
    config.card_images_dir = @images
    @downloader = FakeDownloader.new(SOURCES.zip([ File.binread(build_catalog_zip), fixture("krcg/vtes.json"),
                                                   fixture("twda_sample.json") ])
                                            .to_h { |slug, body| [ Source::REGISTRY.fetch(slug)[:url], body ] })
    config.sources.downloader = @downloader
    config.sources.image_http = FakeImageHttp.new
  end

  teardown do
    FileUtils.remove_entry(@images)
    config = Rails.configuration.x
    config.card_images_dir, config.sources.downloader, config.sources.image_http = @previous
  end

  def fixture(name) = file_fixture(name).binread

  def imported(slug, status = "succeeded")
    ImportRun.create!(source: Source.fetch(slug), trigger: "scheduled", status:, submitted_at: Time.current,
                      started_at: Time.current, finished_at: (Time.current unless status == "running"))
  end

  def scheduled(**options) = Knowledge::SyncJob.perform_now(**options)

  test "ING-15 the routine talks to Ollama alone and leaves the downloads to the sources job" do
    hosts = []
    original = Net::HTTP.method(:start)
    Net::HTTP.define_singleton_method(:start) do |host, port, *, **|
      hosts << "#{host}:#{port}"
      raise Errno::ECONNREFUSED
    end
    ollama = Ai::Embeddings::Ollama.new(Knowledge::Settings.current)
    Ai::Embeddings.define_singleton_method(:current) { |**| ollama }
    write_manifest(add_guide)

    assert_enqueued_with(job: Sources::SyncJob) { scheduled }

    assert_equal [ "127.0.0.1:11434" ], hosts.uniq
    assert_empty @downloader.requested
  ensure
    Net::HTTP.define_singleton_method(:start, original)
  end

  test "ING-16 the sources synchronization chains the routine" do
    assert_enqueued_with(job: Knowledge::SyncJob, args: [ { chained: true } ]) { Sources::SyncJob.perform_now }
  end

  test "ING-38 a scheduled execution asks for the sources that never succeeded" do
    imported("vekn_cards")
    imported("krcg_vtes")
    imported("krcg_twda", "failed")

    assert_enqueued_with(job: Sources::SyncJob) { scheduled }
  end

  test "ING-38 nothing is asked for when chained, from the command line, while importing or once all succeeded" do
    assert_no_enqueued_jobs do
      scheduled(chained: true)
      Knowledge::Routine.new(trigger: "cli").call
    end

    running = imported("vekn_cards", "running")
    assert_no_enqueued_jobs { scheduled }
    running.destroy!

    SOURCES.each { imported(_1) }
    assert_no_enqueued_jobs { scheduled }
  end

  test "ING-38 only one sources synchronization is allowed at a time" do
    assert_equal [ 1, :discard ], [ Sources::SyncJob.concurrency_limit, Sources::SyncJob.concurrency_on_conflict ]
  end

  test "ING-39 an empty database is rebuilt from the folder and the sources with no command" do
    write_source("official/rulebook.html", file_fixture("knowledge/rulebook.html").read)
    write_manifest(add_guide, entry(id: "rulebook", path: "official/rulebook.html", title: "Rulebook", author: "VEKN",
                                    language: "en", category: "official_rules", authority: "official"))
    assert_empty Card.all

    scheduled
    perform_enqueued_jobs(only: Sources::SyncJob)
    perform_enqueued_jobs(only: Knowledge::SyncJob)

    assert_equal %w[card document ruling twda_deck], Knowledge::Chunk.current.distinct.pluck(:kind).sort
    assert_equal %w[guide rulebook], Knowledge::Chunk.current.document.distinct.pluck(:document_key).sort
  end

  test "ING-28 the routine's parameters come from the environment, with a default when absent or invalid" do
    defaults = Knowledge::SyncSettings.from_env({})
    assert_equal [ "resources/knowledge", "every hour at minute 30", 50, 5_242_880 ],
                 [ defaults.sources_dir, defaults.schedule, defaults.budget_minutes, defaults.max_file_bytes ]

    set = Knowledge::SyncSettings.from_env({ "KNOWLEDGE_SOURCES_DIR" => "/srv/k", "KNOWLEDGE_SYNC_SCHEDULE" => "every day at 2am",
                                           "KNOWLEDGE_SYNC_BUDGET_MINUTES" => "5", "KNOWLEDGE_SYNC_MAX_FILE_BYTES" => "9" })
    assert_equal [ "/srv/k", "every day at 2am", 5, 9 ],
                 [ set.sources_dir, set.schedule, set.budget_minutes, set.max_file_bytes ]

    invalid = Knowledge::SyncSettings.from_env({ "KNOWLEDGE_SYNC_SCHEDULE" => "often", "KNOWLEDGE_SYNC_BUDGET_MINUTES" => "0" })
    assert_equal [ "every hour at minute 30", 50 ], [ invalid.schedule, invalid.budget_minutes ]
  end

  test "ING-28 a configured schedule is read by a process that has not loaded the scheduler" do
    env = { "RAILS_ENV" => "test", "KNOWLEDGE_SYNC_SCHEDULE" => "0 * * * *" }
    output, status = Open3.capture2e(env, "bin/rails", "runner", "print Knowledge::SyncSettings.current.schedule",
                                     chdir: Rails.root.to_s)

    assert status.success?, output
    assert_equal "0 * * * *", output
  end

  test "ING-28 a schedule that means several crons falls back to the default" do
    values = Knowledge::SyncSettings.from_env({ "KNOWLEDGE_SYNC_SCHEDULE" => "every day at 9:15 and 18:30" })

    assert_equal Knowledge::SyncSettings::DEFAULT_SCHEDULE, values.schedule
  end

  test "ING-28 the recurring task takes its schedule from the variable" do
    ENV["KNOWLEDGE_SYNC_SCHEDULE"] = "every day at 2am"
    task = ActiveSupport::ConfigurationFile.parse(Rails.root.join("config/recurring.yml")).dig("production", "knowledge_sync")

    assert_equal({ "class" => "Knowledge::SyncJob", "schedule" => "every day at 2am" }, task)
  ensure
    ENV.delete("KNOWLEDGE_SYNC_SCHEDULE")
  end
end
