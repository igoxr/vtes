require "test_helper"

class Admin::KnowledgeControllerTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper
  include ProductionErrorPagesHelper
  include KnowledgeFolderHelper

  setup do
    @admin = users(:one)
    @admin.grant_role!("admin")
    @moderator = users(:two)
    @moderator.grant_role!("moderator")
  end

  def rows
    css_select("tbody tr").to_h do |row|
      [ row.css("th").first.children.first.text.strip, row.css("td").map { _1.text.strip } ]
    end
  end

  def visit_page(user = @admin)
    sign_in_as user
    get admin_knowledge_index_path
    assert_response :success
  end

  test "ING-29 an admin or a moderator sees each source and kind with state, chunks and last message" do
    add_guide("gone")
    File.delete(File.join(@sources_dir, "guides/gone.md"))
    write_source("guides/draft.md", "# x")
    write_manifest(add_guide, add_guide("bad", "# only a heading", title: "Bad guide"),
                   entry(id: "gone", title: "Gone guide"), add_guide("old", title: "Old guide", retired: true))
    routine
    write_source("manifest.yml", { "sources" => [ entry, entry(id: "bad", title: "Bad guide"),
                                                  entry(id: "gone", title: "Gone guide"),
                                                  entry(id: "old", title: "Old guide", retired: true),
                                                  add_guide("new", title: "New guide") ] }.to_yaml)
    Card.create!(id: 400_001, kind: :library, name: "Invented", card_type: "Master", text: "Invented.")

    [ @admin, @moderator ].each do |user|
      visit_page(user)

      assert_equal [ "indexado", "1", "" ], rows.fetch("Invented guide")
      assert_equal [ "falhou", "0", I18n.t("import_runs.problems.knowledge_no_sections") ], rows.fetch("Bad guide")
      assert_equal "ausente", rows.fetch("Gone guide").first
      assert_equal [ "retirado", "1" ], rows.fetch("Old guide").first(2)
      assert_equal "pendente", rows.fetch("New guide").first
      assert_equal "sem manifesto", rows.fetch("guides/draft.md").first
      assert_equal "pendente", rows.fetch("Textos de cartas").first
      assert_equal [ "pendente", "0" ], rows.fetch("Rulings").first(2)
    end
  end

  test "ING-29 a kind with no chunk is pendente, and indexado once its chunks are embedded" do
    write_manifest(add_guide)
    visit_page
    [ "Textos de cartas", "Rulings", "Decks da TWDA" ].each do |kind|
      assert_equal [ "pendente", "0" ], rows.fetch(kind).first(2), kind
    end

    Card.create!(id: 400_001, kind: :library, name: "Invented", card_type: "Master", text: "Invented.")
    routine
    visit_page

    assert_equal [ "indexado", "1" ], rows.fetch("Textos de cartas").first(2)
  end

  test "ING-29 a knowledge:index refused because the routine is writing leaves the kinds as they were" do
    write_manifest(add_guide)
    Card.create!(id: 400_001, kind: :library, name: "Invented", card_type: "Master", text: "Invented.")
    routine
    writer = ImportRun.create!(source: Source.fetch("knowledge_index"), trigger: "scheduled", status: "running",
                               submitted_at: Time.current, started_at: Time.current)
    Knowledge::Submission.claim!(import_run: writer, document_key: Knowledge::Indexing::KEY)
    assert Knowledge::Indexing.submit.failed?
    writer.pause!

    visit_page

    assert_equal [ "indexado", "1" ], rows.fetch("Textos de cartas").first(2)
  end

  test "ING-29 a changed file is pendente until it is indexed again" do
    write_manifest(add_guide)
    routine
    write_source("guides/guide.md", "# Changed\n\nText.")

    visit_page

    assert_equal "pendente", rows.fetch("Invented guide").first
  end

  test "ING-30 a person without the role gets 404 and nothing is enqueued" do
    @admin.revoke_role!("admin")
    sign_in_as @admin

    with_production_error_pages do
      get admin_knowledge_index_path
      assert_response :not_found
    end
    assert_no_enqueued_jobs do
      with_production_error_pages { post admin_knowledge_index_path }
    end
    assert_response :not_found
  end

  test "ING-30 an unauthenticated visitor is sent to the sign in" do
    get admin_knowledge_index_path

    assert_redirected_to new_session_path
  end

  test "ING-31 an admin asks for a synchronization and is told it was queued" do
    visit_page
    assert_select "form[action=?] button[type=submit]", admin_knowledge_index_path, "Sincronizar agora"

    assert_enqueued_with(job: Knowledge::SyncJob) { post admin_knowledge_index_path }

    follow_redirect!
    assert_select "body", /Sincronização enfileirada\./
  end

  test "ING-31 while one is running the admin is told so and nothing is enqueued" do
    sign_in_as @admin
    other = ActiveRecord::Base.connection_pool.db_config.new_connection
    other.select_value("SELECT pg_try_advisory_lock(hashtext('knowledge_routine'))")

    assert_no_enqueued_jobs { post admin_knowledge_index_path }

    follow_redirect!
    assert_select "body", /Já há uma sincronização em andamento/
  ensure
    other&.disconnect!
  end

  test "ING-31 a moderator has no button and cannot ask" do
    visit_page(@moderator)
    assert_select "form[action=?]", admin_knowledge_index_path, 0

    assert_no_enqueued_jobs do
      with_production_error_pages { post admin_knowledge_index_path }
    end
    assert_response :not_found
  end

  test "ING-32 with no manifest the page says so and names the folder" do
    visit_page

    assert_select "p", /Não há manifest\.yml válido na pasta de fontes \(.+\)\./
    assert_select "p", text: /#{Regexp.escape(File.basename(@sources_dir))}/
  end

  test "ING-37 a source with no url is warned about, and one with a url is not and keeps it on its chunks" do
    write_manifest(add_guide, add_guide("linked", title: "Linked guide", url: "https://example.test/x"))
    routine

    visit_page

    assert_select "tbody th", text: /Invented guide\s+sem link da fonte original/
    assert_select "tbody th", text: /\A\s*Linked guide\s*\z/
    assert_equal "https://example.test/x", published("linked").sole.metadata["url"]
  end
end
