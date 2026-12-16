require "test_helper"

class Twda::ImportJobTest < ActiveJob::TestCase
  include ImportRunStorageHelper

  test "TAI-02 the job runs the importer for the run and records succeeded with the counts" do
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

  test "TAI-04 the uploaded file is gone once the job has finished" do
    run = ImportRun.submit(user: users(:one), upload: twda_upload).run
    assert run.file_path.file?

    perform_enqueued_jobs

    assert_not run.file_path.exist?
    assert_empty stored_files
  end
end
