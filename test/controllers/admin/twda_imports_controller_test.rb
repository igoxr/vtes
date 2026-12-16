require "test_helper"

class Admin::TwdaImportsControllerTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper
  include ProductionErrorPagesHelper
  include ImportRunStorageHelper

  setup do
    @admin = users(:one)
    @admin.grant_role!("admin")
  end

  test "an admin opens the page with the upload form and the history (TAI-01)" do
    run = ImportRun.submit(user: @admin, upload: twda_upload).run
    sign_in_as @admin

    get admin_twda_imports_path

    assert_response :success
    assert_select "form[action=?][enctype=?] input[type=file][name=file]", admin_twda_imports_path, "multipart/form-data"
    assert_select "tbody tr", 1
    assert_select "tbody tr td", text: run.user.username
    assert_select "tbody tr td", text: I18n.t("import_runs.statuses.queued")
  end

  test "an unauthenticated visitor is sent to the sign in (TAI-01)" do
    get admin_twda_imports_path
    assert_redirected_to new_session_path
  end

  test "an admin upload creates a queued run for them and enqueues the import (TAI-02)" do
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

  test "an invalid upload answers 422 with the pt-BR error and creates no run, file or job (TAI-03)" do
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

  test "an upload above 64 MiB and a missing file are refused with 422 (TAI-03)" do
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

  test "the upload is stored under a UUID name even when the filename tries to escape the directory (TAI-04)" do
    sign_in_as @admin

    post admin_twda_imports_path, params: { file: upload_of(file_fixture("twda_sample.json").read, original_filename: "../../etc/passwd") }

    run = ImportRun.sole
    assert_equal [ ImportRun.storage_dir.join("#{run.file_token}.json") ], stored_files
    assert_not File.exist?(Rails.root.join("etc/passwd"))
  end

  test "a POST without a valid CSRF token creates no run and the form token is accepted (TAI-09)" do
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

  def create_run(user, submitted_at, **attributes)
    ImportRun.create!({ user:, file_token: SecureRandom.uuid, submitted_at: }.merge(attributes))
  end

  # With forgery protection on, a POST without and with a token valid for the session
  # (read from the meta tag of a page the person can open).
  def assert_create_refused_with_404(token_page)
    previous = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = true
    get token_page
    valid_token = css_select("meta[name=csrf-token]").first["content"]
    [ {}, { authenticity_token: valid_token } ].each do |extra|
      assert_no_difference -> { ImportRun.count } do
        assert_no_enqueued_jobs { post admin_twda_imports_path, params: { file: twda_upload }.merge(extra) }
      end
      assert_response :not_found
    end
    assert_empty stored_files
  ensure
    ActionController::Base.allow_forgery_protection = previous
  end

  test "admin and moderator see the 20 newest runs with requester, time, state, counts and messages (TAI-08)" do
    base = Time.zone.parse("2026-12-01 09:00:00")
    other = users(:unconfirmed)
    (0...21).each { |i| create_run(i.even? ? @admin : other, base + i.minutes) }
    done = create_run(other, base + 30.minutes, status: "succeeded", started_at: base + 30.minutes, finished_at: base + 31.minutes,
                      messages_text: "Importação concluída: 3 decks\nAviso: carta 7 sumiu")
    done.counts.create!(name: "decks", value: 3)
    moderator = users(:two)
    moderator.grant_role!("moderator")

    [ @admin, moderator ].each do |viewer|
      sign_in_as viewer
      get admin_twda_imports_path

      assert_response :success
      assert_select "tbody tr", 20
      assert_select "tbody tr:first-child td", text: other.username
      assert_select "tbody tr:first-child td", text: I18n.t("import_runs.statuses.succeeded")
      assert_select "tbody tr:first-child td", text: "decks: 3"
      assert_select "tbody tr:first-child td", text: /Aviso: carta 7 sumiu/
      assert_select "tbody td", text: I18n.l(base + 2.minutes, format: :long), count: 1
      assert_select "tbody td", text: I18n.l(base + 1.minute, format: :long), count: 0
    end
    assert_equal 22, ImportRun.count
  end

  test "a moderator reads the history without the form and gets 404 on create, with or without CSRF token (TAI-13)" do
    moderator = users(:two)
    moderator.grant_role!("moderator")
    sign_in_as moderator

    get admin_twda_imports_path
    assert_response :success
    assert_select "form", count: 0
    assert_select "input[type=file]", count: 0

    assert_create_refused_with_404(admin_twda_imports_path)
  end

  test "a person with no role gets 404 on every route, without data or writes, with or without CSRF token (TAI-14)" do
    create_run(@admin, Time.current, messages_text: "segredo-do-historico")
    sign_in_as users(:two)

    with_production_error_pages do
      get admin_twda_imports_path
      assert_response :not_found
      assert_not_includes response.body, "segredo-do-historico"
      assert_equal 1, ImportRun.count
    end

    assert_create_refused_with_404(account_path)
    assert_equal 1, ImportRun.count
  end
end
