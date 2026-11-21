require "test_helper"

class Catalog::Search::RegexTermTest < ActiveSupport::TestCase
  setup { assert import_catalog_fixture.success? }

  def regex_search(pattern, **params)
    Catalog::CardSearch.new(q: pattern, regex: "1", **params)
  end

  def names(pattern, **params)
    regex_search(pattern, **params).results.records.map(&:name)
  end

  def statement_timeout = Card.connection.select_value("SHOW statement_timeout")

  test "the pattern matches the name regardless of case (CAT-23)" do
    assert_equal [ "Aabbt Kindred" ], names("^aabbt")
    assert_equal [ "Aabbt Kindred" ], names("^AABBT", scope: "name")
  end

  test "an accented pattern matches the unaccented name and text (CAT-23)" do
    assert_equal [ "Céleste Ancien" ], names("^célèste", scope: "name")
    assert_equal [ ".44 Magnum" ], names("^wéapon: gun", kind: "library", scope: "text")
  end

  test "the scope limits the pattern to the name or the text (CAT-23)" do
    assert_empty names("untap phase", scope: "name")
    assert_equal [ "Nameless Wanderer" ], names("untap phase", scope: "text")
    assert_equal [ "Nameless Wanderer" ], names("untap phase")
  end

  test "an invalid pattern sets :invalid_regex, lists nothing, keeps the criteria and leaves the connection usable (CAT-24)" do
    search = regex_search("(abc", kind: "library", scope: "name")

    page = nil
    assert_no_queries_match(/FROM "cards"/) { page = search.results }

    assert_equal :invalid_regex, search.error
    assert_empty page.records
    assert_equal 0, page.total_count
    assert_equal({ "kind" => "library", "q" => "(abc", "scope" => "name", "regex" => "1" }, search.criteria)
    assert_equal [ "Abbot" ], names("^abbot$", kind: "library")
  end

  test "a pattern longer than 200 characters is rejected without running" do
    search = regex_search("a" * 201)

    assert_no_queries_match(/FROM "cards"/) { assert_empty search.results.records }
    assert_equal :invalid_regex, search.error
    assert_equal 201, search.criteria["q"].length
    assert_nil regex_search("a" * 200).error
  end

  test "a pattern exceeding the statement timeout is cancelled and sets :regex_timeout" do
    now = Time.current
    Card.insert_all!([ { id: 290001, kind: "crypt", name: "Slow Vampire", card_type: "Vampire",
                         text: "#{"a" * 1501}z", created_at: now, updated_at: now } ])
    Card.where(id: 290001).update_all("name_search = unaccent(name), text_search = unaccent(text)")
    # Without a limit this backreference pattern takes several seconds on this text.
    search = regex_search('^(a+)(a+)\1\2z$', scope: "text")

    page = nil
    started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    stub_const(Catalog::Search::RegexTerm, :TIMEOUT, "200ms") { page = search.results }
    elapsed = Process.clock_gettime(Process::CLOCK_MONOTONIC) - started

    assert_equal :regex_timeout, search.error
    assert_empty page.records
    assert_operator elapsed, :<, 1.5
    assert_equal [ "Abbot" ], names("^abbot$", kind: "library")
  end

  test "the timed block runs under a 2s statement timeout that does not leak out of it" do
    before = statement_timeout

    assert_equal "2s", Catalog::Search::RegexTerm.timed { statement_timeout }
    assert_equal before, statement_timeout
    regex_search("^aabbt").results
    assert_equal before, statement_timeout
  end

  test "records and total_count are loaded inside the timed transaction" do
    statements = []
    callback = ->(*, payload) { statements << payload[:sql] }
    page = ActiveSupport::Notifications.subscribed(callback, "sql.active_record") do
      regex_search("^a", scope: "name").results
    end

    set_at = statements.rindex { _1.include?("SET LOCAL statement_timeout") }
    rollback_at = statements.each_index.find { |i| i > set_at && statements[i].start_with?("ROLLBACK") }
    select_at = statements.index { _1.include?("FROM \"cards\"") && _1.include?("LIMIT") }
    count_at = statements.index { _1.include?("COUNT(*)") }

    assert_kind_of Array, page.records
    assert_equal [ "Aabbt Kindred", "Aaradhya, The Callous Tyrant" ], page.records.map(&:name)
    assert_equal 2, page.total_count
    assert_operator set_at, :<, select_at
    assert_operator set_at, :<, count_at
    assert_operator select_at, :<, rollback_at
    assert_operator count_at, :<, rollback_at
  end
end
