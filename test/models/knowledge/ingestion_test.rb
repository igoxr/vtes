require "test_helper"

class Knowledge::IngestionTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

  FIXTURE = "knowledge/rulebook.html".freeze

  # Counts what reaches the provider, on top of the fake.
  class Counting < Ai::Embeddings::Fake
    attr_reader :texts
    attr_accessor :model_name, :fail_after

    def initialize
      super(Knowledge::Settings.current)
      @texts = []
    end

    def model = model_name || super

    def embed_documents(batch)
      raise Ai::Embeddings::Error, "down" if fail_after && @texts.size >= fail_after

      @texts.concat(batch)
      super
    end
  end

  setup { @dir = Dir.mktmpdir }
  teardown { FileUtils.remove_entry(@dir) }

  def write(html, name = "rulebook.html")
    File.join(@dir, name).tap { File.binwrite(_1, html) }
  end

  def original = file_fixture(FIXTURE).read

  def ingest(path = write(original), document: "rulebook")
    run = nil
    perform_enqueued_jobs { run = Knowledge::Ingestion.submit(document, path) }
    run.reload
  end

  def with_adapter(adapter)
    original_current = Ai::Embeddings.method(:current)
    Ai::Embeddings.define_singleton_method(:current) { |**| adapter }
    yield
  ensure
    Ai::Embeddings.define_singleton_method(:current, original_current)
  end

  def chunks = Knowledge::Chunk.current.order(:id)

  test "KNW-01 every chunk keeps document, source, type, language, version, section and collection date" do
    assert ingest.succeeded?

    chunk = chunks.find_by!(reference: "rulebook:3-bleeding/3-1-deflection")
    assert_equal [ "rulebook", "document", "en", "Version 1.1, October 2023", "3. Bleeding > 3.1. Deflection" ],
                 [ chunk.document_key, chunk.kind, chunk.language, chunk.document_version, chunk.section ]
    assert_equal [ "vekn_rulebook", "rules_document", "L1" ],
                 [ chunk.source.slug, chunk.source.source_type, chunk.source.reliability_level ]
    assert_not_nil chunk.collected_at
    assert_equal "Rulebook", chunk.metadata["document"]
    assert_equal 6, chunks.count
  end

  test "KNW-01 a section longer than the limit is split into parts of whole paragraphs" do
    long = "<div class='item-page'><h1>1. Long</h1>#{"<p>#{"word " * 300}</p>" * 5}</div>"

    assert ingest(write(long)).succeeded?

    assert_equal %w[rulebook:1-long:1 rulebook:1-long:2 rulebook:1-long:3], chunks.map(&:reference)
    assert chunks.all? { _1.content.size <= 4000 }
  end

  test "KNW-04 only the changed chunks are embedded again and the previous version is kept" do
    ingest
    before = chunks.pluck(:reference, :id).to_h
    adapter = Counting.new

    with_adapter(adapter) do
      assert ingest(write(original.sub("four players", "five players").sub("Version 1.1, October 2023", "Version 1.2, May 2026"))).succeeded?
    end

    assert_equal 2, adapter.texts.size # the edited section and the one that holds the version line
    changed = chunks.find_by!(reference: "rulebook:1-introduction")
    assert_equal 2, changed.version
    previous = Knowledge::Chunk.find(before.fetch("rulebook:1-introduction"))
    assert_not previous.current
    assert_match "four players", previous.content
    kept = chunks.find_by!(reference: "rulebook:3-bleeding")
    assert_equal [ before.fetch("rulebook:3-bleeding"), "Version 1.2, May 2026" ], [ kept.id, kept.document_version ]
  end

  test "KNW-04 a section that left the document stops being current and stays stored" do
    ingest

    ingest(write(original.sub(%r{<h2>3.1. Deflection</h2>\s*<p>[^<]*</p>}, "")))

    assert_nil chunks.find_by(reference: "rulebook:3-bleeding/3-1-deflection")
    assert Knowledge::Chunk.exists?(reference: "rulebook:3-bleeding/3-1-deflection")
  end

  test "KNW-15 a second ingestion of unchanged content creates nothing and calls no provider" do
    ingest
    adapter = Counting.new

    with_adapter(adapter) do
      assert_no_difference -> { Knowledge::Chunk.count } do
        assert ingest.succeeded?
      end
    end

    assert_empty adapter.texts
  end

  test "KNW-03 every chunk records model and dimension, and a new model builds new rows" do
    ingest
    assert_equal [ [ "fake", 64 ] ], chunks.pluck(:embedding_model, :embedding_dimensions).uniq
    old = chunks.map(&:id)
    adapter = Counting.new
    adapter.model_name = "fake-2"

    with_adapter(adapter) { assert ingest.succeeded? }

    assert_equal [ "fake-2" ], chunks.pluck(:embedding_model).uniq
    assert_equal [ "fake" ], Knowledge::Chunk.where(id: old).pluck(:embedding_model).uniq
  end

  test "KNW-08 the task stores the content before enqueueing, and the job reads that copy" do
    path = write(original)

    run = nil
    assert_enqueued_with(job: Knowledge::IngestJob) { run = Knowledge::Ingestion.submit("rulebook", path) }
    File.delete(path)
    assert_equal original, Knowledge::Submission.find_by!(import_run_id: run.id).content

    perform_enqueued_jobs

    assert run.reload.succeeded?
    assert_equal 0, Knowledge::Submission.count
    assert_equal 6, chunks.count
  end

  test "KNW-08 a failing job records its failure in the run and publishes nothing" do
    ingest
    adapter = Counting.new
    adapter.model_name = "fake-2"
    adapter.fail_after = 0

    run = with_adapter(adapter) { ingest }

    assert run.failed?
    assert_equal I18n.t("import_runs.problems.knowledge_embedding_failed"), run.messages_text
    assert_equal [ "fake" ], chunks.pluck(:embedding_model).uniq
    assert_equal 0, Knowledge::Submission.count
  end

  test "KNW-11 a missing, empty or truncated file keeps the published chunks" do
    ingest
    published = chunks.pluck(:id, :content)

    { File.join(@dir, "absent.html") => :knowledge_file_unreadable,
      write("<html><body>nothing</body></html>", "empty.html") => :knowledge_no_sections,
      write("\xFF\xFE".b, "binary.html") => :knowledge_file_unreadable,
      write("<div class='item-page'><h1>1. One</h1><p>x</p></div>", "cut.html") => :knowledge_truncated }.each do |path, problem|
      run = ingest(path)

      assert run.failed?, problem
      assert_equal I18n.t("import_runs.problems.#{problem}"), run.messages_text
      assert_equal published, chunks.pluck(:id, :content)
    end
  end

  test "KNW-16 a second request for a document being ingested is refused" do
    path = write(original)
    first = Knowledge::Ingestion.submit("rulebook", path)

    second = Knowledge::Ingestion.submit("rulebook", path)

    assert second.failed?
    assert_equal I18n.t("import_runs.problems.knowledge_in_progress"), second.messages_text
    assert first.reload.queued?
  end

  test "KNW-16 indexing and the ingestion of a document never write the same chunks together" do
    path = write(original)
    Knowledge::Ingestion.submit("rulebook", path)
    assert Knowledge::Indexing.submit.failed?

    Knowledge::Submission.delete_all
    ImportRun.update_all(status: "failed", finished_at: Time.current, started_at: Time.current)
    assert Knowledge::Indexing.submit.queued?
    second = Knowledge::Ingestion.submit("rulebook", path)

    assert second.failed?
    assert_equal I18n.t("import_runs.problems.knowledge_in_progress"), second.messages_text
  end

  test "KNW-11 the truncation guard counts sections whose titles repeat" do
    repeated = "<div class='item-page'>#{"<h1>1. Part</h1><p>text</p>" * 10}</div>"
    assert ingest(write(repeated)).succeeded?
    assert_equal 10, chunks.count

    run = ingest(write("<div class='item-page'>#{"<h1>1. Part</h1><p>text</p>" * 4}</div>", "cut.html"))

    assert run.failed?
    assert_equal 10, chunks.count
  end

  test "KNW-01 a heading that already ends in a number does not collide with a repeated one" do
    html = "<div class='item-page'><h1>Foo</h1><p>a</p><h1>Foo</h1><p>b</p><h1>Foo 2</h1><p>c</p></div>"

    assert ingest(write(html)).succeeded?

    assert_equal %w[rulebook:foo rulebook:foo-2 rulebook:foo-2-2], chunks.map(&:reference)
  end

  test "KNW-16 a run that died is released, and a long one that is alive is not" do
    path = write(original)
    run = Knowledge::Ingestion.submit("rulebook", path)
    run.update_columns(status: "running", started_at: 2.hours.ago, submitted_at: 2.hours.ago)

    assert_equal 0, ImportRun.fail_stale!

    Knowledge::Submission.update_all(updated_at: 2.hours.ago)
    assert Knowledge::Ingestion.submit("rulebook", path).queued?
    assert run.reload.failed?
  end
end
