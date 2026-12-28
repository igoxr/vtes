require "test_helper"

class Knowledge::RoutineTest < ActiveSupport::TestCase
  include KnowledgeFolderHelper

  test "ING-01 a listed file is ingested once and again only when its content or its manifest entry changes" do
    write_manifest(add_guide)

    assert_equal [ "succeeded" ], routine.runs.map(&:status)
    assert_equal 1, published.size
    assert_empty routine.runs

    write_manifest(entry(note: "outdated"))
    embedded = @adapter.texts.size
    assert_equal [ "succeeded" ], routine.runs.map(&:status)
    assert_equal embedded, @adapter.texts.size, "a metadata change embeds nothing"
    assert_equal "outdated", published.sole.metadata["note"]

    write_source("guides/guide.md", KnowledgeFolderHelper::GUIDE.sub("early", "late"))
    assert_equal 1, routine.runs.size
    assert_includes published.sole.content, "late"
  end

  test "ING-01 a change of the manifest language alone reaches the chunks" do
    write_manifest(add_guide)
    routine

    write_manifest(entry(language: "en"))
    routine

    assert_equal "en", published.sole.language
  end

  test "ING-03 a refused entry is reported in pt-BR and the others are processed" do
    write_source("guides/b.md", KnowledgeFolderHelper::GUIDE)
    write_manifest(add_guide, entry(id: "a", author: nil), entry(id: "b"), entry(id: "b"),
                   entry(id: "out", path: "../secret.md"))

    report = routine

    assert_equal %w[b guide], Knowledge::Chunk.current.distinct.pluck(:document_key).sort
    assert_equal %w[a b out], report.refused.map(&:first).sort
    assert_match(/author/, report.refused.assoc("a").last)
  end

  test "ING-04 only the three official ids in HTML may be official, and community entries cannot take them" do
    write_source("guides/x.html", "<div class='item-page'><h1>1. A</h1><p>b</p></div>")
    write_source("official/rulebook.html", file_fixture("knowledge/rulebook.html").read)
    write_manifest(add_guide("fake", authority: "official"),
                   entry(id: "rulebook", path: "guides/x.html"),
                   entry(id: "corpus", path: "guides/fake.md"),
                   entry(id: "a:b", path: "guides/fake.md"),
                   entry(id: "judges_guide", path: "official/rulebook.html", authority: "official",
                         category: "official_rules", language: "en"))

    report = routine

    assert_equal %w[a:b corpus fake rulebook], report.refused.map(&:first).sort
    assert_equal %w[judges_guide], Knowledge::Chunk.current.distinct.pluck(:document_key)
    assert_equal "L1", published("judges_guide").first.source.reliability_level
  end

  test "ING-06 markdown chunks keep the heading path, the manifest data, the page and the source marks" do
    write_manifest(add_guide("guide", <<~MD, note: "old", url: "https://example.test/g", source: "Somewhere"))
      # Invented guide
      ## 1. Bleeding
      <!-- p. 2 -->
      ### Early
      <details><summary>Cards</summary>
      Bleed early. [Codex]
      </details>
      <!-- p. 7 -->
      ### Late
      Bleed late.
    MD

    routine

    early, late = published.to_a
    assert_equal "Invented guide > 1. Bleeding > Early", early.section
    assert_equal "guide:invented-guide/1-bleeding/early", early.reference
    assert_equal "Cards\nBleed early. [Codex]", early.content
    assert_equal [ "Early", "pt-BR" ], [ early.title, early.language ]
    assert_equal({ "document" => "Invented guide", "url" => "https://example.test/g", "author" => "Somebody",
                   "year" => 2020, "category" => "strategy_guide", "authority" => "community", "note" => "old", "page" => 2 },
                 early.metadata)
    assert_equal 7, late.metadata["page"]
    assert_equal [ "kb_guide", "L4", "Somebody" ],
                 [ early.source.slug, early.source.reliability_level, early.source.attribution ]
  end

  test "ING-34 the routine runs on synthetic files with the fake provider" do
    assert_equal :fake, Rails.configuration.x.ai.embeddings
    write_manifest(add_guide)

    assert_predicate routine.runs.sole, :succeeded?
  end

  def failed_message(report) = report.runs.sole.tap { assert_predicate _1, :failed? }.messages_text

  def problem(key) = I18n.t("import_runs.problems.#{key}")

  test "ING-02 a file under the three folders with no entry stays out and is reported" do
    write_source("card_lists/draft.md", KnowledgeFolderHelper::GUIDE)
    write_source("official/extra.html", "<p>x</p>")
    write_source("notes.md", "outside the folders")
    write_manifest(add_guide)

    report = routine

    assert_equal %w[card_lists/draft.md official/extra.html], report.unlisted
    assert_equal %w[guide], Knowledge::Chunk.current.distinct.pluck(:document_key)
  end

  test "ING-05 a file too large or not UTF-8 is refused, once, and the published chunks stay" do
    write_manifest(add_guide)
    routine
    before = published.map(&:content)

    write_source("guides/guide.md", "# A\n\n\xFF\xFE".b)
    assert_equal problem(:knowledge_file_unreadable), failed_message(routine)
    assert_empty routine.runs, "the same refused file makes no new run"

    ENV["KNOWLEDGE_SYNC_MAX_FILE_BYTES"] = "10"
    write_source("guides/guide.md", "# A\n\n#{"b" * 20}")
    assert_equal problem(:knowledge_file_too_large), failed_message(routine)
    assert_equal before, published.map(&:content)
  ensure
    ENV.delete("KNOWLEDGE_SYNC_MAX_FILE_BYTES")
  end

  test "ING-07 every part of a split table repeats its header" do
    ENV["KNOWLEDGE_CHUNK_MAX_CHARS"] = "80"
    rows = (1..6).map { "| #{_1} | Card number #{_1} |" }
    write_manifest(add_guide("guide", "# Cards\n\n| # | Card |\n|--:|---|\n#{rows.join("\n")}\n"))

    routine

    parts = published.map(&:content)
    assert_operator parts.size, :>, 1
    parts.each { assert _1.start_with?("| # | Card |\n|--:|---|\n|"), _1 }
    assert_equal rows, parts.flat_map { _1.lines(chomp: true).drop(2) }
  ensure
    ENV.delete("KNOWLEDGE_CHUNK_MAX_CHARS")
  end

  test "ING-08 a section of links to other sections makes no chunk" do
    write_manifest(add_guide("guide", <<~MD))
      # Guide
      ## Sumário
      1. [Basics](#1-basics)
      - [Annex](#annex)
      ## Basics
      See [the annex](#annex) for more.
    MD

    routine

    assert_equal [ "Basics" ], published.map(&:title)
  end

  test "ING-09 a missing file, an empty folder or a broken manifest retire nothing" do
    write_manifest(add_guide)
    routine
    ids = published.ids

    File.delete(File.join(@sources_dir, "guides/guide.md"))
    assert_empty routine.runs
    write_source("manifest.yml", "sources: [")
    assert_empty routine.runs
    FileUtils.rm_rf(Dir.glob("#{@sources_dir}/*"))
    assert_empty routine.runs

    assert_equal ids, published.ids
  end

  test "ING-11 a changed file with no section or far fewer sections keeps the published chunks" do
    full = (1..5).map { "## #{_1}. Part\n\nText #{_1}." }.join("\n\n")
    write_manifest(add_guide("guide", "# Guide\n\n#{full}"))
    routine
    ids = published.ids

    write_source("guides/guide.md", "# Guide\n")
    assert_equal problem(:knowledge_no_sections), failed_message(routine)
    write_source("guides/guide.md", "# Guide\n\n## 1. Part\n\nText.")
    assert_equal problem(:knowledge_truncated), failed_message(routine)
    assert_empty routine.runs

    assert_equal ids, published.ids
  end

  def add_card(id, name)
    Card.create!(id:, kind: :library, name:, card_type: "Master", text: "Invented text of #{name}. " * 3)
  end

  # Each batch takes an hour on this clock, and the budget is 50 minutes.
  def slow_clock
    now = 0
    @adapter.on_batch = -> { now += 3600 }
    -> { now }
  end

  def guide_of(parts) = "# Guide\n\n" + (1..parts).map { "## #{_1}. Part\n\nText #{_1}." }.join("\n\n")

  def one_per_batch
    ENV["KNOWLEDGE_EMBEDDING_BATCH_SIZE"] = "1"
    yield
  ensure
    ENV.delete("KNOWLEDGE_EMBEDDING_BATCH_SIZE")
  end

  test "ING-12 a failed execution leaves the published set of a file and of a kind as it was" do
    one_per_batch do
      write_manifest(add_guide("guide", guide_of(3)))
      card = add_card(300_001, "Invented One")
      routine
      before = Knowledge::Chunk.current.order(:id).pluck(:id, :content)

      write_source("guides/guide.md", guide_of(3).gsub("Text", "New text"))
      card.update!(text: "Changed text. " * 3)
      @adapter.fail_after = @adapter.texts.size + 1
      routine

      assert_equal before, Knowledge::Chunk.current.order(:id).pluck(:id, :content)
    end
  end

  test "ING-12 a kind of the database that fails halfway keeps its published set" do
    one_per_batch do
      write_manifest(add_guide)
      cards = [ add_card(300_006, "Invented Six"), add_card(300_007, "Invented Seven") ]
      routine
      before = Knowledge::Chunk.current.order(:id).pluck(:id, :content)

      cards.each { _1.update!(text: "Changed text of #{_1.name}. " * 3) }
      @adapter.fail_after = @adapter.texts.size + 1

      assert_equal %w[failed], routine.runs.map(&:status)
      assert_equal before, Knowledge::Chunk.current.order(:id).pluck(:id, :content)
    end
  end

  test "ING-13 a changed source keeps the previous version of each changed chunk" do
    write_manifest(add_guide)
    routine
    old = published.sole

    write_source("guides/guide.md", KnowledgeFolderHelper::GUIDE.sub("early", "late"))
    routine

    assert_equal [ false, 1 ], [ old.reload.current, old.version ]
    assert_includes old.content, "early"
    assert_equal 2, published.sole.version
  end

  test "ING-14 the changed files are processed before the kinds of the database" do
    add_card(300_002, "Invented Two")
    write_manifest(add_guide)

    assert_equal %w[kb_guide knowledge_index], routine.runs.map { _1.source.slug }
    assert_equal 1, Knowledge::Chunk.current.card.count
  end

  test "ING-18 an execution out of time stops after the batch and keeps what it embedded as pending" do
    one_per_batch do
      write_manifest(add_guide("guide", guide_of(3)), add_guide("other", guide_of(1)))
      add_card(300_003, "Invented Three")

      runs = routine(clock: slow_clock).runs

      assert_equal [ [ "skipped", "pausado, continua na próxima execução" ] ], runs.map { [ _1.status, _1.messages_text ] }
      assert_equal 1, Knowledge::Chunk.pending.count
      assert_empty Knowledge::Chunk.current
      assert_empty Knowledge::Submission.all
    end
  end

  test "ING-19 the execution after a stop embeds only what is not already pending" do
    one_per_batch do
      write_manifest(add_guide("guide", guide_of(3)))
      routine(clock: slow_clock)
      @adapter.on_batch = nil

      routine

      assert_equal 3, @adapter.texts.size
      assert_equal 3, published.size
      assert_empty Knowledge::Chunk.pending
    end
  end

  test "ING-19 the execution after a failure embeds only what is not already pending" do
    one_per_batch do
      write_manifest(add_guide("guide", guide_of(3)))
      @adapter.fail_after = 2
      routine
      @adapter.fail_after = nil

      routine

      assert_equal 3, @adapter.texts.size
      assert_equal 3, published.size
    end
  end

  test "ING-20 with the provider down the run fails in pt-BR, nothing else starts and the next one tries again" do
    write_manifest(add_guide, add_guide("other"))
    add_card(300_004, "Invented Four")
    @adapter.fail_after = 0

    run = routine.runs.sole
    assert_equal [ "failed", I18n.t("import_runs.problems.knowledge_embedding_failed") ], [ run.status, run.messages_text ]

    @adapter.fail_after = nil
    assert_equal %w[succeeded succeeded succeeded], routine.runs.map(&:status)
  end

  test "ING-21 a second execution is refused while one is running" do
    write_manifest(add_guide)
    other = ActiveRecord::Base.connection_pool.db_config.new_connection
    other.select_value("SELECT pg_try_advisory_lock(hashtext('knowledge_routine'))")

    report = routine

    assert report.busy
    assert_empty ImportRun.all
    assert Knowledge::Routine.running?
  ensure
    other&.disconnect!
  end

  test "ING-21 a set another command is writing is left for the next execution" do
    write_manifest(add_guide)
    manual = ImportRun.create!(source: Source.fetch("knowledge_index"), trigger: "cli", status: "queued",
                               submitted_at: Time.current)
    Knowledge::Submission.claim!(import_run: manual, document_key: "guide")

    assert_empty routine.runs
    assert_equal [ manual ], ImportRun.all.to_a
  end

  test "ING-23 an execution with nothing changed creates no run" do
    add_card(300_005, "Invented Five")
    write_manifest(add_guide)
    routine

    assert_no_difference -> { ImportRun.count } do
      assert_empty routine.runs
    end
  end

  test "ING-24 a new embedding model embeds every published document again, community files included" do
    write_manifest(add_guide)
    routine
    Knowledge::Chunk.current.sole.dup.tap do |orphan|
      orphan.update!(reference: "gone:a", document_key: "gone")
    end

    @adapter.model_name = "another-model"
    routine

    assert_equal %w[another-model], Knowledge::Chunk.current.distinct.pluck(:embedding_model)
    assert_equal %w[gone guide], Knowledge::Chunk.current.pluck(:document_key).sort
  end

  test "ING-29 a file restored after a refusal is indexed again and no longer failed" do
    write_manifest(add_guide)
    routine
    write_source("guides/guide.md", "")
    routine
    write_source("guides/guide.md", KnowledgeFolderHelper::GUIDE)
    embedded = @adapter.texts.size

    routine

    assert_equal "succeeded", ImportRun.where(source: published.first.source).order(:id).last.status
    assert_equal embedded, @adapter.texts.size
    assert_equal :indexed, Knowledge::Status.new.rows.find { _1.name == "Invented guide" }.state
  end

  test "ING-29 a file restored after a pause drops what was left pending" do
    write_manifest(add_guide)
    routine
    Knowledge::Chunk.create!(published.first.attributes.except("id", "created_at", "updated_at")
                                      .merge("reference" => "guide:left-over", "current" => false, "pending" => true))
    source = published.first.source
    ImportRun.create!(source:, trigger: "scheduled", status: "skipped", file_hash: "other", submitted_at: Time.current,
                      finished_at: Time.current)

    routine

    assert_empty Knowledge::Chunk.pending
    assert_equal :indexed, Knowledge::Status.new.rows.find { _1.name == "Invented guide" }.state
  end
end
