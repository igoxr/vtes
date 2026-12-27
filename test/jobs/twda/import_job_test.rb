require "test_helper"

class Twda::ImportJobTest < ActiveJob::TestCase
  include ImportRunStorageHelper

  test "the job runs the importer for the run and records succeeded with the counts (TAI-02)" do
    run = ImportRun.submit(user: users(:one), upload: twda_upload).run

    perform_enqueued_jobs

    run.reload
    assert_equal "succeeded", run.status
    assert_not_nil run.started_at
    assert_not_nil run.finished_at
    assert_equal 8, run.counts.find_by!(name: "decks").value
    assert_equal 8, Twda::Deck.count
    assert_match(/\AImportação concluída: 8 decks/, run.messages_text)
  end

  test "the uploaded file is gone once the job has finished (TAI-04)" do
    run = ImportRun.submit(user: users(:one), upload: twda_upload).run
    assert run.file_path.file?

    perform_enqueued_jobs

    assert_not run.file_path.exist?
    assert_empty stored_files
  end

  TWDA_TABLES = [ Twda::Country, Twda::Event, Twda::Deck, Twda::DeckCard ].freeze

  def twda_rows = TWDA_TABLES.map { |model| model.order(:id).pluck(:id) }

  def run_job_for(upload = twda_upload)
    ImportRun.submit(user: users(:one), upload:).run
  end

  test "an importer failure becomes a failed run with the error message and the file removed (TAI-06)" do
    run = run_job_for
    File.write(run.file_path, "{ not json")
    perform_enqueued_jobs

    run.reload
    assert_equal "failed", run.status
    assert_not_nil run.finished_at
    assert_match(/\AImportação rejeitada; .*\nErro: JSON inválido: /m, run.messages_text)
    assert_not run.file_path.exist?
  end

  test "a lock held by another import fails the run with the operational message and keeps the data (TAI-07)" do
    # A country the source does not list: an applied import would prune it. No import runs
    # before the lock (its transaction-level lock would stay held until the test ends).
    Twda::Country.create!(code: "ZZ", name: "Sentinela")
    before = twda_rows

    config = ActiveRecord::Base.connection_db_config.configuration_hash
    other = PG.connect(dbname: config[:database], host: config[:host], user: config[:username],
                       password: config[:password], port: config[:port])
    assert_equal "t", other.exec("SELECT pg_try_advisory_lock(#{Catalog::Importer::LOCK_KEY})").getvalue(0, 0)

    run = run_job_for
    perform_enqueued_jobs

    run.reload
    assert_equal "failed", run.status
    assert_equal "Importação rejeitada; os dados TWDA publicados não foram alterados.\n" \
                 "Erro: importação em andamento; tente novamente mais tarde", run.messages_text
    assert_equal before, twda_rows
    assert_not run.file_path.exist?
  ensure
    other&.close
  end

  test "the job stores the importer result as is, with every warning the rake output caps (TAI-10)" do
    run = run_job_for
    perform_enqueued_jobs

    result = Twda::Importer.new(file_fixture("twda_sample.json").to_s).call
    assert_equal result.full_messages.join("\n"), run.reload.messages_text
    assert_operator run.messages_text.lines.size, :>, result.messages.size
    assert_equal result.counts.stringify_keys, run.counts.to_h { [ _1.name, _1.value ] }
  end

  test "a run whose file vanished fails with file_missing and does not call the importer (TAI-06)" do
    run = run_job_for
    File.delete(run.file_path)

    perform_enqueued_jobs

    run.reload
    assert_equal [ "failed", I18n.t("import_runs.problems.file_missing") ], [ run.status, run.messages_text ]
    assert_not_includes run.messages_text, run.file_token
  end

  test "an unexpected error rolls the import back, fails the run without the exception text and re-raises (TAI-07)" do
    perform_enqueued_jobs { run_job_for }
    before = twda_rows
    # One deck fewer: without the rollback the import would already have pruned it.
    smaller = JSON.parse(file_fixture("twda_sample.json").read).tap { |data| data.delete(data.keys.first) }
    run = run_job_for(upload_of(JSON.generate(smaller)))
    original = Twda::Importer.instance_method(:prune_orphans)
    Twda::Importer.send(:define_method, :prune_orphans) { raise "secret SQL detail" }

    assert_raises(RuntimeError) { perform_enqueued_jobs }

    run.reload
    assert_equal [ "failed", I18n.t("import_runs.problems.unexpected_error") ], [ run.status, run.messages_text ]
    assert_not_includes run.messages_text, "secret"
    assert_equal before, twda_rows
    assert_not run.file_path.exist?
  ensure
    Twda::Importer.send(:define_method, :prune_orphans, original)
    Twda::Importer.send(:private, :prune_orphans)
  end

  test "a redelivered job for a running run runs the import again and ends succeeded (TAI-12)" do
    run = run_job_for
    assert run.start!, "the first delivery was cut short after start!"
    assert_equal "running", run.reload.status

    Twda::ImportJob.perform_now(run)

    run.reload
    assert_equal "succeeded", run.status
    assert_equal 8, Twda::Deck.count
    assert_not run.file_path.exist?
  end

  test "a redelivery for a terminal run is a no-op (TAI-12)" do
    run = run_job_for
    perform_enqueued_jobs
    finished_at = run.reload.finished_at

    assert_no_difference -> { Twda::Deck.count } do
      Twda::ImportJob.perform_now(run)
    end
    assert_equal [ "succeeded", finished_at ], [ run.reload.status, run.finished_at ]
  end

  test "SRC-15 a partial upload ends as a failed run with both deck counts and keeps the published decks" do
    previous = Rails.configuration.x.sources.twda_max_deck_drop
    Rails.configuration.x.sources.twda_max_deck_drop = 0.01
    assert Twda::Importer.new(file_fixture("twda_sample.json").to_s).call.success?
    data = JSON.parse(file_fixture("twda_sample.json").read).except("10009")
    run = ImportRun.submit(user: users(:one), upload: upload_of(JSON.generate(data))).run

    Twda::ImportJob.perform_now(run)

    assert_equal "failed", run.reload.status
    assert_includes run.messages_text, "7 decks no arquivo, 8 publicados"
    assert_equal 8, Twda::Deck.count
  ensure
    Rails.configuration.x.sources.twda_max_deck_drop = previous
  end
end
