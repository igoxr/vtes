require "test_helper"

class ImportRunTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper
  include ImportRunStorageHelper

  setup { @user = users(:one) }

  test "TAI-02 submit stores the upload, creates a queued run for the user and enqueues the job" do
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

  test "TAI-02 start! moves a queued run to running and finish! records the terminal state with counts" do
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

  test "TAI-02 start! refuses a run that is not queued" do
    run = ImportRun.submit(user: @user, upload: twda_upload).run
    assert run.start!
    assert_not run.start!
  end
end
