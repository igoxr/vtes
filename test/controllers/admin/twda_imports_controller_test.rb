require "test_helper"

class Admin::TwdaImportsControllerTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper
  include ImportRunStorageHelper

  setup do
    @admin = users(:one)
    @admin.grant_role!("admin")
  end

  test "TAI-01 an admin opens the page with the upload form and the history" do
    run = ImportRun.submit(user: @admin, upload: twda_upload).run
    sign_in_as @admin

    get admin_twda_imports_path

    assert_response :success
    assert_select "form[action=?][enctype=?] input[type=file][name=file]", admin_twda_imports_path, "multipart/form-data"
    assert_select "tbody tr", 1
    assert_select "tbody tr td", text: run.user.username
    assert_select "tbody tr td", text: I18n.t("import_runs.statuses.queued")
  end

  test "TAI-01 an unauthenticated visitor is sent to the sign in" do
    get admin_twda_imports_path
    assert_redirected_to new_session_path
  end

  test "TAI-02 an admin upload creates a queued run for them and enqueues the import" do
    sign_in_as @admin

    assert_difference -> { ImportRun.count }, 1 do
      assert_enqueued_with(job: Twda::ImportJob) do
        post admin_twda_imports_path, params: { file: twda_upload }
      end
    end

    assert_redirected_to admin_twda_imports_path
    run = ImportRun.last
    assert_equal [ @admin, "queued" ], [ run.user, run.status ]

    perform_enqueued_jobs
    assert_equal "succeeded", run.reload.status
    follow_redirect!
    assert_select "tbody td", text: I18n.t("import_runs.statuses.succeeded")
  end
end
