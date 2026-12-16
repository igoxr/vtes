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

  test "TAI-03 an invalid upload answers 422 with the pt-BR error and creates no run, file or job" do
    sign_in_as @admin

    assert_no_difference -> { ImportRun.count } do
      assert_no_enqueued_jobs do
        post admin_twda_imports_path, params: { file: upload_of("{ not json") }
      end
    end

    assert_response :unprocessable_content
    assert_select "ul.error li", text: /\AErro: JSON inválido: /
    assert_empty stored_files
  end

  test "TAI-03 an upload above 64 MiB and a missing file are refused with 422" do
    sign_in_as @admin

    stub_const(Twda::Source, :MAX_BYTES, 100) do
      post admin_twda_imports_path, params: { file: twda_upload }
    end
    assert_response :unprocessable_content
    assert_select "ul.error li", text: "Erro: arquivo excede o limite de 100 bytes"

    post admin_twda_imports_path
    assert_response :unprocessable_content
    assert_select "ul.error li", text: "selecione um arquivo JSON da TWDA"
    assert_equal 0, ImportRun.count
  end

  test "TAI-04 the upload is stored under a UUID name even when the filename tries to escape the directory" do
    sign_in_as @admin

    post admin_twda_imports_path, params: { file: upload_of(file_fixture("twda_sample.json").read, original_filename: "../../etc/passwd") }

    run = ImportRun.sole
    assert_equal [ ImportRun.storage_dir.join("#{run.file_token}.json") ], stored_files
    assert_not File.exist?(Rails.root.join("etc/passwd"))
  end

  test "TAI-09 a POST without a valid CSRF token creates no run and the form token is accepted" do
    sign_in_as @admin
    previous = ActionController::Base.allow_forgery_protection
    begin
      ActionController::Base.allow_forgery_protection = true

      assert_no_difference -> { ImportRun.count } do
        post admin_twda_imports_path, params: { file: twda_upload }
      end
      assert_response :unprocessable_content
      assert_empty stored_files

      get admin_twda_imports_path
      token = css_select("form[action='#{admin_twda_imports_path}'] input[name=authenticity_token]").first["value"]

      assert_difference -> { ImportRun.count }, 1 do
        post admin_twda_imports_path, params: { file: twda_upload, authenticity_token: token }
      end
      assert_redirected_to admin_twda_imports_path
    ensure
      ActionController::Base.allow_forgery_protection = previous
    end
  end
end
