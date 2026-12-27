require "test_helper"

# Every import run is recorded, whoever starts it (SRC-06).
class ImportRunRecordTest < ActiveSupport::TestCase
  include ImportRunStorageHelper

  setup { @file = file_fixture("twda_sample.json") }

  def result(success: true, errors: [])
    Twda::ImportResult.new(success:, errors:, warnings: [], counts: success ? { decks: 3, events: 2, countries: 1, lines: 0,
                                                                                resolved: 0, unresolved: 0, removed: 0 } : {})
  end

  test "SRC-06 track stores source, trigger, file hash, user, times, status, counts and messages" do
    during = nil
    run = ImportRun.track(source: "krcg_twda", trigger: "cli", path: @file.to_s) do
      during = ImportRun.sole.status
      result
    end

    assert_equal "running", during
    run.reload
    assert_equal [ "krcg_twda", "cli", "succeeded", nil, nil ], [ run.source.slug, run.trigger, run.status, run.user, run.file_token ]
    assert_equal Digest::SHA256.file(@file).hexdigest, run.file_hash
    assert_equal [ run.submitted_at, false ], [ run.started_at, run.finished_at.nil? ]
    assert_equal 3, run.counts.find_by!(name: "decks").value
    assert_match(/\AImportação concluída: 3 decks/, run.messages_text)

    by_user = ImportRun.track(source: "krcg_twda", trigger: "scheduled", path: @file.to_s, user: users(:one)) { result }
    assert_equal [ users(:one), "scheduled" ], [ by_user.user, by_user.trigger ]
  end

  test "SRC-06 track closes a failure result as failed with its messages" do
    run = ImportRun.track(source: "krcg_twda", trigger: "cli", path: @file.to_s) do
      result(success: false, errors: [ Twda::ImportError.new(key: :import_in_progress) ])
    end

    assert_equal "failed", run.reload.status
    assert_not_nil run.finished_at
    assert_includes run.messages_text, "Importação rejeitada"
    assert_equal 2, run.messages_text.lines.size
  end

  test "SRC-06 track closes the run as failed and re-raises when the import raises" do
    error = assert_raises(RuntimeError) do
      ImportRun.track(source: "vekn_cards", trigger: "cli", path: @file.to_s) { raise "boom" }
    end

    assert_equal "boom", error.message
    run = ImportRun.sole
    assert_equal [ "failed", "erro inesperado na importação; os dados publicados não foram alterados" ], [ run.status, run.messages_text ]
    assert_not_nil run.finished_at
  end

  test "SRC-06 track records a run without a hash when the file does not exist" do
    run = ImportRun.track(source: "vekn_cards", trigger: "cli", path: "/nonexistent/x.zip") { result(success: false) }

    assert_equal [ "failed", nil ], [ run.status, run.file_hash ]
  end

  test "SRC-06 record! stores a finished run without a file" do
    skipped = ImportRun.record!(source: "krcg_vtes", trigger: "scheduled", status: "skipped", message: "sem mudança", file_hash: "abc")
    failed = ImportRun.record!(source: "krcg_twda", trigger: "scheduled", status: "failed", message: "download falhou")

    assert_equal [ "krcg_vtes", "scheduled", "skipped", "sem mudança", "abc", nil ],
                 [ skipped.source.slug, skipped.trigger, skipped.status, skipped.messages_text, skipped.file_hash, skipped.user ]
    assert_equal [ "failed", nil ], [ failed.status, failed.file_hash ]
    [ skipped, failed ].each { assert_not_nil _1.finished_at }
  end

  test "SRC-06 the reaper closes a stale run that has no file" do
    run = travel_to(31.minutes.ago) do
      ImportRun.create!(source: Source.fetch("vekn_cards"), trigger: "cli", status: "running", submitted_at: Time.current,
                        started_at: Time.current)
    end

    assert_equal 1, ImportRun.fail_stale!
    assert_equal [ "failed", I18n.t("import_runs.problems.interrupted") ], [ run.reload.status, run.messages_text ]
  end

  test "SRC-06 an upload stores the TWDA source, the upload trigger and the file hash" do
    run = ImportRun.submit(user: users(:one), upload: twda_upload).run

    assert_equal [ "krcg_twda", "upload", users(:one) ], [ run.source.slug, run.trigger, run.user ]
    assert_equal Digest::SHA256.file(@file).hexdigest, run.file_hash
  end
end
