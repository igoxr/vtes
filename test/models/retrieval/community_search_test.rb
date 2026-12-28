require "test_helper"

class Retrieval::CommunitySearchTest < ActiveSupport::TestCase
  include KnowledgeFolderHelper

  RULE = "<div class='item-page'><h1>3.1. Deflection</h1><p>A blocked or redirected bleed stops at the new target.</p></div>"

  setup do
    write_source("official/rulebook.html", RULE)
    @official = entry(id: "rulebook", path: "official/rulebook.html", title: "Rulebook", author: "VEKN",
                      language: "en", category: "official_rules", authority: "official")
    @guide = add_guide("guide", "# Guide\n\n## 3.1 Deflection tips\n\nA blocked or redirected bleed bleed bleed.\n",
                       note: "old cards", url: "https://example.test/g")
    write_manifest(@official, @guide)
    routine
  end

  def search(query, **options) = Retrieval::HybridSearch.new(query, adapter: @adapter, **options).call.hits

  def keys(hits) = hits.map { _1.chunk.document_key }

  test "ING-10 a retired source stays indexed and no search returns it, even with its file gone" do
    ids = published.ids
    write_manifest(@official, @guide.merge("retired" => true))
    File.delete(File.join(@sources_dir, "guides/guide.md"))

    routine

    assert_equal ids, published.ids
    assert_equal %w[rulebook], keys(search("redirected bleed")).uniq

    write_manifest(@official, @guide)
    routine
    assert_includes keys(search("redirected bleed")), "guide"
  end

  test "ING-10 a new retired entry is indexed and never searchable" do
    write_manifest(@official, @guide, add_guide("late", retired: true))

    routine

    assert_not_empty published("late")
    assert_not_includes keys(search("bleed the prey")), "late"
  end

  test "ING-17 a rules question ranks the official chunk above every community chunk" do
    assert_equal "rulebook", keys(search("redirected bleed bleed bleed", intent: :rules)).first
    assert_includes keys(search("redirected bleed bleed bleed", intent: :rules)), "guide"
  end

  test "ING-25 a community chunk carries its title, author, year, note and the não oficial flag" do
    hit = search("bleed").find { _1.chunk.document_key == "guide" }

    assert_equal({ title: "Invented guide", author: "Somebody", year: 2020, note: "old cards",
                   url: "https://example.test/g", official: false, label: "não oficial" }, hit.citation)
    assert_equal [ true, nil ], search("bleed").find { _1.chunk.document_key == "rulebook" }.citation.values_at(:official, :label)
  end

  test "ING-26 a section number in the query matches only official documents" do
    hits = search("section 3.1")

    structured = hits.select { _1.ranks.key?(:structured) }
    assert_equal %w[rulebook], keys(structured)
  end
end
