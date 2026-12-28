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
end
