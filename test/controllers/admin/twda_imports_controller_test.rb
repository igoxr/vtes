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
    assert_select "main form", count: 0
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

  # Turbo throws "references itself" and empties the frame when the loaded frame's src equals the
  # requested URL; the frame load must come back complete and without any src.
  test "a frame reload returns the current run and the history in a frame with no self-referencing src (TAI-05)" do
    base = Time.zone.parse("2026-12-01 09:00:00")
    create_run(@admin, base - 1.hour).update!(status: "succeeded", started_at: base - 1.hour, finished_at: base - 59.minutes)
    create_run(@admin, base).update!(status: "running", started_at: base)
    sign_in_as @admin

    get admin_twda_imports_path, headers: { "Turbo-Frame" => "import_runs" }

    assert_response :success
    frames = css_select("turbo-frame#import_runs")
    assert_equal 1, frames.size
    assert_nil frames.first["src"]
    assert_no_match(/src=["'][^"']*#{Regexp.escape(admin_twda_imports_path)}/, response.body)
    assert_select "turbo-frame#import_runs" do
      assert_select "#current_run dd .badge", I18n.t("import_runs.statuses.running")
      assert_select "table tbody tr", 2
      assert_select "[data-controller=refresh][data-refresh-url-value=?]", admin_twda_imports_path
    end
  end

  test "the page shows the current run's state and times, without a percentage, and reloads only while it is active (TAI-05)" do
    base = Time.zone.parse("2026-12-01 09:00:00")
    run = create_run(@admin, base)
    sign_in_as @admin

    { "queued" => {}, "running" => { started_at: base + 1.minute },
      "succeeded" => { finished_at: base + 2.minutes }, "failed" => { messages_text: I18n.t("import_runs.problems.interrupted") } }.each do |status, attributes|
      run.update!(status:, **attributes)
      # The first GET is the page; the second is what the frame's reload() asks for.
      [ {}, { "Turbo-Frame" => "import_runs" } ].each do |headers|
        get admin_twda_imports_path, headers: headers

        assert_response :success
        assert_select "turbo-frame#import_runs:not([src])[aria-live=polite]" do
          assert_select "#current_run h2", I18n.t("admin.twda_imports.index.current_run")
          assert_select "#current_run dd .badge", I18n.t("import_runs.statuses.#{status}")
          assert_select "#current_run dd time[datetime=?]", base.iso8601, I18n.l(base, format: :long)
          assert_select "#current_run dd time", 1 + (run.started_at ? 1 : 0) + (run.finished_at ? 1 : 0)
          assert_select "[hidden][data-controller=refresh][data-refresh-interval-value='5000'][data-refresh-url-value=?]", admin_twda_imports_path,
                        count: status.in?(%w[queued running]) ? 1 : 0
        end
        assert_select "progress, [role=progressbar], .progress", 0
        assert_no_match(/\d\s*%/, css_select("turbo-frame#import_runs").text)
      end
    end
    assert_select "#current_run dd time[datetime=?]", (base + 1.minute).iso8601
    assert_select "#current_run dd time[datetime=?]", (base + 2.minutes).iso8601
    assert_select "#current_run dd", text: I18n.t("import_runs.problems.interrupted")
  end

  test "the form has a labelled, described file field; an invalid submit marks it, ties the error and takes the focus (TAI-11)" do
    sign_in_as @admin
    create_run(@admin, Time.current)

    get admin_twda_imports_path
    assert_select "[style]", 0
    assert_select ".btn-primary", 1
    assert_select "label.form-label[for=file]", I18n.t("admin.twda_imports.index.file")
    assert_select "input#file[type=file][aria-describedby=file-description]:not([aria-invalid]):not([autofocus])", 1
    assert_select "#file-description", I18n.t("admin.twda_imports.index.file_description")
    assert_select "#current_run dt", I18n.t("admin.twda_imports.index.status")
    assert_select "#current_run .badge", I18n.t("import_runs.statuses.queued")
    form = css_select("form[enctype='multipart/form-data']").sole
    assert_equal 1, form.css("button.btn-primary[type=submit]").size
    assert_equal 1, form.css("button.btn-primary[type=submit] > svg.icon-upload[aria-hidden=true]:first-child").size

    # The gesture: submit the form with no file chosen.
    post form["action"], params: { form.css("input[type=file]").sole["name"] => "" }

    assert_response :unprocessable_content
    assert_select "input#file.is-invalid[aria-invalid=true][aria-describedby='file-description file-error'][autofocus]", 1
    assert_select "#file-error.invalid-feedback li", I18n.t("import_runs.problems.file_required")
    assert_select "[style]", 0
  end

  test "the moderator page has no primary button and no inline style (TAI-11)" do
    moderator = users(:two)
    moderator.grant_role!("moderator")
    sign_in_as moderator

    get admin_twda_imports_path
    assert_select ".btn-primary", 0
    assert_select "[style]", 0
  end

  test "SRC-06 the page lists every run with source and origin, and Sistema when no user started it" do
    base = Time.zone.parse("2026-12-01 09:00:00")
    create_run(@admin, base)
    ImportRun.create!(source: Source.fetch("krcg_twda"), user: @admin, submitted_at: base + 1.minute)
    ImportRun.record!(source: "vekn_cards", trigger: "cli", status: "failed", message: "x")
    ImportRun.record!(source: "krcg_vtes", trigger: "scheduled", status: "skipped", message: "y")
    sign_in_as @admin

    get admin_twda_imports_path

    assert_response :success
    assert_select "tbody tr", 4
    { Source::REGISTRY["krcg_vtes"][:name] => 1, Source::REGISTRY["vekn_cards"][:name] => 1, "Agendada" => 1,
      "Linha de comando" => 1, "Envio" => 2, "Sistema" => 2, "Sem mudanças" => 1, "—" => nil }.each do |text, count|
      assert_select "tbody td", { text:, minimum: 1 }.merge(count ? { count: } : {})
    end
    assert_select "#current_run dd", text: "Sistema"
    assert_select "#current_run dd", text: "Agendada"
    assert_select "#current_run dd", text: Source::REGISTRY["krcg_vtes"][:name]
  end
end
