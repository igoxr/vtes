require "test_helper"

class ImportRunTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper
  include ImportRunStorageHelper

  setup { @user = users(:one) }

  test "submit stores the upload, creates a queued run for the user and enqueues the job (TAI-02)" do
    submission = nil
    assert_enqueued_jobs 1, only: Twda::ImportJob do
      submission = ImportRun.submit(user: @user, upload: twda_upload)
    end

    run = submission.run
    assert submission.success?
    assert_predicate run, :persisted?
    assert_equal [ @user, "queued" ], [ run.user, run.status ]
    assert_in_delta Time.current, run.submitted_at, 5
    assert_nil run.started_at
    assert_nil run.finished_at
    assert_match ImportRun::TOKEN_FORMAT, run.file_token
    assert_equal file_fixture("twda_sample.json").binread, run.file_path.binread
    assert_equal ActiveJob::Base.queue_adapter.enqueued_jobs.last["job_id"], run.job_id
  end

  test "start! moves a queued run to running and finish! records the terminal state with counts (TAI-02)" do
    run = ImportRun.submit(user: @user, upload: twda_upload).run

    assert run.start!
    assert_equal "running", run.status
    assert_not_nil run.started_at

    counts = { decks: 8, events: 8, countries: 4, lines: 312, resolved: 2, unresolved: 310, removed: 0 }
    result = Twda::ImportResult.new(success: true, counts: counts, errors: [], warnings: [])
    assert run.finish!(result)

    run.reload
    assert_equal "succeeded", run.status
    assert_not_nil run.finished_at
    assert_equal(counts.stringify_keys, run.counts.to_h { [ _1.name, _1.value ] })
    assert_not run.finish!(result), "a terminal run does not move again"
  end

  test "start! refuses a run that already reached a terminal state (TAI-02)" do
    run = ImportRun.submit(user: @user, upload: twda_upload).run
    assert run.start!
    run.finish!(Twda::ImportResult.failure([]))

    assert_not run.start!
    assert_equal "failed", run.reload.status
  end

  def assert_rejected(upload, message)
    assert_no_difference -> { ImportRun.count } do
      assert_no_enqueued_jobs do
        submission = ImportRun.submit(user: @user, upload:)

        assert_not submission.success?
        assert_nil submission.run
        message.is_a?(Regexp) ? assert_match(message, submission.errors.first) : assert_equal(message, submission.errors.first)
      end
    end
    assert_empty stored_files
  end

  test "an upload above 64 MiB is rejected without a run, a file or a job (TAI-03)" do
    stub_const(Twda::Source, :MAX_BYTES, 100) do
      assert_rejected twda_upload, "Erro: arquivo excede o limite de 100 bytes"
    end
    assert_equal 64.megabytes, Twda::Source::MAX_BYTES
  end

  test "an upload with invalid UTF-8 is rejected (TAI-03)" do
    assert_rejected upload_of("{\"a\": \"\xFF\xFE\"}".b), "Erro: arquivo não está em UTF-8 válido"
  end

  test "an upload that is not valid JSON is rejected (TAI-03)" do
    assert_rejected upload_of("{ not json"), /\AErro: JSON inválido: /
  end

  test "JSON that is not an accepted TWDA source is rejected (TAI-03)" do
    assert_rejected upload_of("[1, 2]"), "Erro: o arquivo deve conter um objeto JSON não vazio com um deck por chave"
    assert_rejected upload_of('{"1": {"id": "x"}}'), /\AErro: deck 1: id x diferente da chave/
  end

  test "a missing file is rejected with the pt-BR file_required message (TAI-03)" do
    assert_rejected nil, "selecione um arquivo JSON da TWDA"
    assert_rejected "texto", "selecione um arquivo JSON da TWDA"
  end

  test "the stored file gets a server-generated UUID name, whatever the original filename (TAI-04)" do
    run = ImportRun.submit(user: @user, upload: upload_of(file_fixture("twda_sample.json").read, original_filename: "../../etc/passwd")).run

    assert_equal [ ImportRun.storage_dir.join("#{run.file_token}.json") ], stored_files
    assert_match ImportRun::TOKEN_FORMAT, run.file_token
    assert_equal ImportRun.storage_dir.join("#{run.file_token}.json"), run.file_path
    assert_not_includes run.attributes.values.map(&:to_s).join, "passwd"
    assert_equal "0600", format("%04o", run.file_path.stat.mode & 0o7777)
  end

  test "file_path refuses a token that is not a UUID (TAI-04)" do
    [ "../../etc/passwd", "abc", "", nil, "0bbf344e-f63e-41bf-9b74-0fc82e91ae61/../x" ].each do |token|
      assert_raises(ArgumentError, token.inspect) { ImportRun.new(file_token: token).file_path }
    end
  end

  test "the file is deleted when the run finishes and when it fails (TAI-04)" do
    done = ImportRun.submit(user: @user, upload: twda_upload).run
    done.start!
    assert done.file_path.file?
    done.finish!(Twda::ImportResult.failure([ Twda::ImportError.new(key: :import_in_progress) ]))
    assert_not done.file_path.exist?

    failed = ImportRun.submit(user: @user, upload: twda_upload).run
    assert failed.fail!(:enqueue_failed)
    assert_not failed.file_path.exist?
    assert_empty stored_files
  end

  test "a failed enqueue marks the run failed, deletes the file and reports the error (TAI-04)" do
    Twda::ImportJob.define_singleton_method(:perform_later) { |*| raise "queue down" }
    submission = ImportRun.submit(user: @user, upload: twda_upload)

    assert_not submission.success?
    assert_equal [ I18n.t("import_runs.problems.enqueue_failed") ], submission.errors
    run = ImportRun.sole
    assert_equal "failed", run.status
    assert_equal I18n.t("import_runs.problems.enqueue_failed"), run.messages_text
    assert_empty stored_files
  ensure
    Twda::ImportJob.singleton_class.remove_method(:perform_later)
  end

  test "finish! persists the terminal state, counts, every pt-BR message, requester and timestamps (TAI-06)" do
    run = ImportRun.submit(user: @user, upload: twda_upload).run
    run.start!
    counts = { decks: 1, events: 1, countries: 1, lines: 60, resolved: 0, unresolved: 60, removed: 0 }
    warnings = (1..60).map { |i| Twda::ImportError.new(key: :card_missing, card_id: i, value: "Carta #{i}", count: 1) }

    assert run.finish!(Twda::ImportResult.new(success: true, counts:, errors: [], warnings:))

    run.reload
    assert_equal [ @user, "succeeded" ], [ run.user, run.status ]
    assert_not_nil run.submitted_at
    assert_not_nil run.finished_at
    assert_equal counts.stringify_keys, run.counts.to_h { [ _1.name, _1.value ] }
    assert_equal 61, run.messages_text.lines.size
    assert_match(/\AImportação concluída: 1 decks, 1 eventos/, run.messages_text)
    assert_includes run.messages_text, "Aviso: carta 60 (Carta 60) não existe no catálogo"
  end

  test "a failed result is stored as failed with its error lines and no counts (TAI-06)" do
    run = ImportRun.submit(user: @user, upload: twda_upload).run
    run.start!

    run.finish!(Twda::ImportResult.failure([ Twda::ImportError.new(key: :import_in_progress) ]))

    run.reload
    assert_equal "failed", run.status
    assert_not_nil run.finished_at
    assert_empty run.counts
    assert_equal "Importação rejeitada; os dados TWDA publicados não foram alterados.\nErro: importação em andamento; tente novamente mais tarde",
                 run.messages_text
  end

  test "fail! stores the pt-BR message of file_missing and unexpected_error (TAI-06)" do
    { file_missing: "o arquivo enviado não foi encontrado; envie-o novamente",
      unexpected_error: "erro inesperado na importação; os dados TWDA publicados não foram alterados" }.each do |key, message|
      run = ImportRun.submit(user: @user, upload: twda_upload).run
      run.start!

      assert run.fail!(key)

      assert_equal [ "failed", message ], [ run.reload.status, run.messages_text ]
      assert_not_nil run.finished_at
    end
  end

  test "start! accepts a running run (redelivery after a graceful stop) and renews started_at (TAI-12)" do
    run = ImportRun.submit(user: @user, upload: twda_upload).run
    first = Time.zone.parse("2026-12-16 10:00:00")
    travel_to(first) { assert run.start! }

    travel_to(first + 10.seconds) { assert run.start! }

    assert_equal [ "running", first + 10.seconds ], [ run.reload.status, run.started_at ]
    assert_nil run.finished_at
    assert run.file_path.file?
  end

  test "fail_stale! fails queued and running runs older than 30 minutes as interrupted and deletes the file (TAI-12)" do
    now = Time.zone.parse("2026-12-16 12:00:00")
    queued_old = queued_recent = running_old = running_recent = done = nil
    travel_to(now - 31.minutes) do
      queued_old = ImportRun.submit(user: @user, upload: twda_upload).run
      running_old = ImportRun.submit(user: @user, upload: twda_upload).run
      running_old.start!
      done = ImportRun.submit(user: @user, upload: twda_upload).run
      done.start!
      done.finish!(Twda::ImportResult.new(success: true, counts: {}, errors: [], warnings: []))
    end
    travel_to(now - 29.minutes) do
      queued_recent = ImportRun.submit(user: @user, upload: twda_upload).run
      running_recent = ImportRun.submit(user: @user, upload: twda_upload).run
      running_recent.start!
    end

    assert_equal 2, ImportRun.fail_stale!(now:)

    [ queued_old, running_old ].each do |run|
      run.reload
      assert_equal [ "failed", I18n.t("import_runs.problems.interrupted") ], [ run.status, run.messages_text ]
      assert_not_nil run.finished_at
      assert_not run.file_path.exist?
    end
    assert_equal [ "queued", "running", "succeeded" ], [ queued_recent, running_recent, done ].map { _1.reload.status }
    assert queued_recent.file_path.file? && running_recent.file_path.file?
    assert_equal 0, ImportRun.fail_stale!(now:)
  end

  def create_run(user, submitted_at, **attributes)
    ImportRun.create!({ user:, file_token: SecureRandom.uuid, submitted_at: }.merge(attributes))
  end

  test "recent returns the 20 newest runs, newest first, while every run stays stored (TAI-08)" do
    base = Time.zone.parse("2026-12-01 09:00:00")
    runs = (0...22).map { |i| create_run(@user, base + i.minutes) }
    tie = create_run(@user, base + 21.minutes)

    recent = ImportRun.recent.to_a

    assert_equal 20, recent.size
    assert_equal [ tie, runs[21], *runs[3..20].reverse ].map(&:id), recent.map(&:id)
    assert_equal 23, ImportRun.count
  end
end
