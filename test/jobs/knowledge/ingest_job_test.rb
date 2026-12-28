require "test_helper"

class Knowledge::IngestJobTest < ActiveJob::TestCase
  test "KNW-08 a run without its stored content fails instead of reading a file" do
    run = ImportRun.create!(source: Source.fetch("vekn_rulebook"), trigger: "cli", status: "queued", submitted_at: Time.current)

    Knowledge::IngestJob.perform_now(run)

    assert run.reload.failed?
  end

  test "KNW-08 a run that already finished is left alone" do
    run = ImportRun.create!(source: Source.fetch("vekn_rulebook"), trigger: "cli", status: "queued", submitted_at: Time.current)
    run.fail!(:interrupted)

    assert_no_changes -> { run.reload.messages_text } do
      Knowledge::IngestJob.perform_now(run)
    end
  end
end
