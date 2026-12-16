require "test_helper"

class ImportRunReaperJobTest < ActiveJob::TestCase
  include ImportRunStorageHelper

  test "the reaper job fails a run stuck for more than 30 minutes and leaves no file behind (TAI-12)" do
    run = nil
    travel_to(31.minutes.ago) do
      run = ImportRun.submit(user: users(:one), upload: twda_upload).run
      run.start!
    end

    ImportRunReaperJob.perform_now

    run.reload
    assert_equal [ "failed", I18n.t("import_runs.problems.interrupted") ], [ run.status, run.messages_text ]
    assert_empty stored_files
  end

  test "the reaper runs every 10 minutes in production only (TAI-12)" do
    schedule = YAML.safe_load(Rails.root.join("config/recurring.yml").read, aliases: true)

    assert_equal({ "class" => "ImportRunReaperJob", "schedule" => "every 10 minutes" }, schedule.dig("production", "import_run_reaper"))
    assert_nil schedule.dig("development", "import_run_reaper")
    assert_nil schedule.dig("test", "import_run_reaper")
  end
end
