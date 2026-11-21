require "test_helper"

class Catalog::CardSearchTest < ActiveSupport::TestCase
  setup { assert import_catalog_fixture.success? }

  def search(page: 1, **params)
    Catalog::CardSearch.new(params).results(page:)
  end

  def names(page: 1, **params)
    search(page:, **params).records.map(&:name)
  end

  # Inserts cards the fixture lacks and fills the search columns the same way the importer does.
  def insert_cards(rows)
    now = Time.current
    Card.insert_all!(rows.map { { card_type: "Vampire", text: "", created_at: now, updated_at: now, **_1 } })
    Card.where(id: rows.map { _1[:id] }).update_all("name_search = unaccent(name), text_search = unaccent(text)")
  end

  test "without criteria only the selected kind is listed, never mixed (CAT-08)" do
    crypt = search
    library = search(kind: "library")

    assert_equal 6, crypt.total_count
    assert_equal [ "crypt" ], crypt.records.map(&:kind).uniq
    assert_equal 6, library.total_count
    assert_equal [ "library" ], library.records.map(&:kind).uniq
  end

  test "an invalid kind falls back to crypt" do
    result = Catalog::CardSearch.new(kind: "deck")

    assert_equal "crypt", result.kind
    assert_equal [ "crypt" ], result.results.records.map(&:kind).uniq
  end

  test "the term ignores case and accents (CAT-09)" do
    assert_equal [ "Céleste Ancien" ], names(q: "celeste")
    assert_equal [ "Céleste Ancien" ], names(q: "CÉLESTE")
  end

  test "the scope limits the term to the name or the text (CAT-22)" do
    assert_equal [ "Nameless Wanderer" ], names(q: "untap phase")
    assert_equal [ "Nameless Wanderer" ], names(q: "untap phase", scope: "text")
    assert_empty names(q: "untap phase", scope: "name")
    assert_equal [ "Céleste Ancien" ], names(q: "ancien", scope: "name")
    assert_empty names(q: "ancien", scope: "text")
  end

  test "an unknown scope searches name and text" do
    search = Catalog::CardSearch.new(q: "untap phase", scope: "flavor")

    assert_equal "all", search.criteria["scope"]
    assert_equal [ "Nameless Wanderer" ], search.results.records.map(&:name)
  end

  test "% and _ in the term are literal" do
    insert_cards([
      { id: 290001, kind: "crypt", name: "Percent Vampire", text: "Gains 50% blood." },
      { id: 290002, kind: "crypt", name: "Plain Vampire", text: "Gains 50 blood." },
      { id: 290003, kind: "crypt", name: "Under_Score", text: "" },
      { id: 290004, kind: "crypt", name: "UnderXScore", text: "" }
    ])

    assert_equal [ "Percent Vampire" ], names(q: "50%")
    assert_equal [ "Under_Score" ], names(q: "under_score")
  end

  test "results are ordered alphabetically by name" do
    assert_equal [ ".44 Magnum", "Abbot", "Independent Gambit", "Path Devotion", "Spirit Ward", "Unaligned Vote" ],
                 names(kind: "library")
  end

  test "pages hold 50 cards and page 2 holds the remaining ones (CAT-13)" do
    insert_cards((1..55).map { |n| { id: 290100 + n, kind: "crypt", name: format("Zz Filler %02d", n) } })
    all = Card.crypt.order(Arel.sql("lower(name_search), id")).pluck(:name)

    first = search(page: 1)
    second = search(page: 2)

    assert_equal 61, first.total_count
    assert_equal 2, first.total_pages
    assert_equal 50, first.records.size
    assert_equal all.first(50), first.records.map(&:name)
    assert_equal all.drop(50), second.records.map(&:name)
    assert_equal 2, second.page
  end

  test "an invalid page becomes page 1" do
    [ 0, "0", "abc", -3, nil ].each do |page|
      result = search(page:)

      assert_equal 1, result.page, page.inspect
      assert_equal 6, result.records.size
    end
  end

  test "a page past the last one lists nothing, even beyond the integer range" do
    [ 2, "99999999999999999999" ].each do |page|
      result = search(page:)

      assert_empty result.records, page.inspect
      assert_equal 6, result.total_count
    end
  end

  test "criteria keep the normalized kind, term and scope; the term is capped at 200 characters" do
    criteria = Catalog::CardSearch.new(kind: "library", q: "  ward  ", scope: "name", extra: "x").criteria
    long = Catalog::CardSearch.new(q: "a" * 250).criteria

    assert_equal({ "kind" => "library", "q" => "ward", "scope" => "name" }, criteria)
    assert_equal 200, long["q"].length
  end
end
