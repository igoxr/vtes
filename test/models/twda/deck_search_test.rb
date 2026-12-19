require "test_helper"

class Twda::DeckSearchTest < ActiveSupport::TestCase
  # Builds a deck with its own event (or a shared one passed in).
  def make_deck(external_id, name: "Deck #{external_id}", player: "Player", event: nil, event_name: "Event #{external_id}",
                date: "2022-01-01", clan: nil, label: nil, tags: [], lines: [])
    event ||= make_event(event_name, date)
    deck = Twda::Deck.create!(external_id:, name:, player:, event:, archetype_clan: clan, archetype_label: label)
    tags.each { deck.archetype_disciplines.create!(discipline_abbrev: _1) }
    lines.each_with_index do |(external_card_id, card_id), position|
      deck.deck_cards.create!(external_card_id:, card_id:, kind: "crypt", count: 1, position:, printed_name: "Card #{external_card_id}")
    end
    deck
  end

  def make_event(name, date)
    Twda::Event.create!(name:, date:, identity_key: Twda::Event.identity_key_for(url: nil, name:, date:, place: nil, country_code: nil))
  end

  def search(params = {}) = Twda::DeckSearch.new(params)

  def ids(**params) = search(params).results.records.map(&:external_id)

  # Statements reaching the database; the query cache is emptied first.
  def count_queries(&block)
    ActiveRecord::Base.connection.clear_query_cache
    count = 0
    counter = ->(*, payload) { count += 1 unless payload[:name].in?([ "SCHEMA", "TRANSACTION" ]) || payload[:cached] }
    ActiveSupport::Notifications.subscribed(counter, "sql.active_record", &block)
    count
  end

  # --- TWDA-11 ---------------------------------------------------------------

  test "the default order is event date descending, then external ID ascending (TWDA-11)" do
    make_deck("b", date: "2022-05-01")
    make_deck("a", date: "2022-05-01")
    make_deck("c", date: "2023-01-01")
    make_deck("d", date: "2021-01-01")

    assert_equal %w[c a b d], ids
  end

  test "51 decks give a page of 50 and a page of 1; a page past the last is empty without a records query (TWDA-11)" do
    event = make_event("Big", "2022-01-01")
    51.times { |i| make_deck(format("d%02d", i), event:) }

    first = search.results(page: 1)
    second = search.results(page: 2)
    assert_equal [ 50, 51, 2 ], [ first.records.size, first.total_count, first.total_pages ]
    assert_equal [ "d50" ], second.records.map(&:external_id)

    third = nil
    queries = count_queries { third = search.results(page: 3) }
    assert_equal [ [], 51 ], [ third.records, third.total_count ]
    assert_equal 1, queries
    assert_equal 1, search.results(page: "-4").page
  end

  # --- TWDA-12 ---------------------------------------------------------------

  test "q matches a substring of deck name, event or player, ignoring case and accents (TWDA-12)" do
    make_deck("name", name: "Ministério da Safadeza")
    make_deck("event", event_name: "Coupe de PÂRIS")
    make_deck("player", player: "Antti Penttilä")
    make_deck("other")

    assert_equal %w[name], ids(q: "ministerio")
    assert_equal %w[event], ids(q: "paris")
    assert_equal %w[player], ids(q: "PENTTILA")
    assert_equal [], ids(q: "nowhere")
  end

  test "% and _ in the text are literal (TWDA-12)" do
    make_deck("percent", name: "100% Toreador")
    make_deck("plain", name: "100 Toreador")
    make_deck("underscore", name: "a_b")
    make_deck("ab", name: "axb")

    assert_equal %w[percent], ids(q: "100%")
    assert_equal %w[underscore], ids(q: "a_b")
  end

  test "q and a filter combine by AND (TWDA-12)" do
    make_deck("both", name: "Ventrue Lawyers", date: "2021-03-01")
    make_deck("text_only", name: "Ventrue Hall", date: "2020-03-01")
    make_deck("year_only", name: "Other", date: "2021-04-01")

    assert_equal %w[both], ids(q: "ventrue", year: "2021")
  end

  # --- TWDA-13 ---------------------------------------------------------------

  test "event, player and year filters apply alone and together (TWDA-13)" do
    make_deck("a", player: "Ana Souza", event_name: "Sede de Vitae", date: "2021-12-13")
    make_deck("b", player: "Bruno", event_name: "Sede de Vitae Part 2", date: "2022-01-10")
    make_deck("c", player: "Ana Souza", event_name: "Atlantic Cup", date: "2022-05-21")

    assert_equal %w[b a], ids(event: "sede de")
    assert_equal %w[c a], ids(player: "ana")
    assert_equal %w[c b], ids(year: "2022")
    assert_equal %w[b], ids(event: "vitae", year: "2022", player: "bru")
    assert_equal %w[a], ids(event: "vitae", player: "ana", year: "2021")
  end

  test "an invalid year is ignored (TWDA-13)" do
    make_deck("a", date: "2021-01-01")
    make_deck("b", date: "1999-01-01")

    assert_equal %w[a b], ids(year: "abc")
    assert_equal %w[a b], ids(year: "1800")
    assert_equal({}, search(year: "abc").criteria)
    assert_equal %w[b], ids(year: "1999")
  end

  test "the year filter accepts the bounds 1990 and 2100 and ignores 1989 and 2101 (TWDA-13)" do
    make_deck("low", date: "1990-01-01")
    make_deck("high", date: "2100-12-31")
    make_deck("mid", date: "2021-06-01")

    assert_equal %w[low], ids(year: "1990")
    assert_equal %w[high], ids(year: "2100")
    %w[1989 2101].each do |year|
      assert_equal %w[high mid low], ids(year:), year
      assert_equal({}, search(year:).criteria, year)
    end
  end

  test "decks with the same player and event text in distinct events are all returned (TWDA-13 edge)" do
    make_deck("one", player: "Same Player", event_name: "Same Event", date: "2020-01-01")
    make_deck("two", player: "Same Player", event_name: "Same Event", date: "2021-01-01")

    assert_equal 2, Twda::Event.count
    assert_equal %w[two one], ids(player: "Same Player", event: "Same Event")
  end

  # --- TWDA-14 ---------------------------------------------------------------

  test "sorting by event breaks a tie on name and date by external ID (TWDA-14)" do
    event = make_event("Same Event", "2022-01-01")
    %w[9 1 5].each { make_deck(_1, event:) }

    assert_equal %w[1 5 9], ids(sort: "event")
    assert_equal %w[1 5 9], ids(sort: "date")
  end

  test "each supported sort orders with a stable external ID tie-break (TWDA-14)" do
    make_deck("3", name: "beta", player: "Zé", event_name: "Ánfora", date: "2020-01-01")
    make_deck("1", name: "Alpha", player: "ana", event_name: "Copa", date: "2021-01-01")
    make_deck("2", name: "alpha", player: "Ana", event_name: "anfora", date: "2022-01-01")

    assert_equal %w[1 2 3], ids(sort: "name")
    assert_equal %w[2 3 1], ids(sort: "event") # same normalized event: date descending
    assert_equal %w[1 2 3], ids(sort: "player")
    assert_equal %w[2 1 3], ids(sort: "date")
  end

  test "an unknown sort falls back to the default and never reaches the SQL (TWDA-14)" do
    make_deck("old", date: "2020-01-01")
    make_deck("new", date: "2022-01-01")

    assert_equal %w[new old], ids(sort: "x")
    assert_equal %w[new old], ids(sort: "twda_decks.id; DROP TABLE twda_decks")
    assert_equal "date", search(sort: "x").sort
    assert_not search(sort: "x").criteria.key?("sort")
    assert_equal 2, Twda::Deck.count
  end

  # --- TWDA-18 ---------------------------------------------------------------

  test "card_id matches only decks with a resolved line of that card (TWDA-18)" do
    card = Card.create!(id: 201393, kind: "crypt", name: "Tupdog", name_search: "Tupdog", card_type: "Vampire")
    make_deck("resolved", lines: [ [ 201393, card.id ] ])
    make_deck("unresolved", lines: [ [ 201393, nil ] ])
    make_deck("other")

    assert_equal %w[resolved], ids(card_id: "201393")
    assert_equal [], ids(card_id: "999999")
  end

  test "a card name without accents matches every homonym; an unknown name is card_not_found (TWDA-18)" do
    g2 = Card.create!(id: 200300, kind: "crypt", name: "Corine Marcón", name_search: "Corine Marcon", card_type: "Vampire", crypt_group: "2")
    g6 = Card.create!(id: 200301, kind: "crypt", name: "Corine Marcón", name_search: "Corine Marcon", card_type: "Vampire", crypt_group: "6")
    make_deck("g2", lines: [ [ g2.id, g2.id ] ])
    make_deck("g6", lines: [ [ g6.id, g6.id ] ])
    make_deck("none")

    assert_equal %w[g2 g6], ids(card: "corine marcon")
    assert_nil search(card: "Corine Marcón").card_error

    missing = search(card: "No Such Card")
    assert_equal :card_not_found, missing.card_error
    assert_equal [ [], 0 ], [ missing.results.records, missing.results.total_count ]
  end

  # --- TWDA-21 ---------------------------------------------------------------

  test "clan, none, discipline and archetype filters (TWDA-21)" do
    make_deck("ventrue", clan: "Ventrue", label: "Ventrue (dom for)", tags: %w[dom for])
    make_deck("ventrue_pre", clan: "Ventrue", label: "Ventrue (dom pre)", tags: %w[dom pre])
    make_deck("tremere", clan: "Tremere", label: "Tremere (dom tha)", tags: %w[dom tha])
    make_deck("no_clan")

    assert_equal %w[ventrue ventrue_pre], ids(clan: "Ventrue")
    assert_equal %w[no_clan], ids(clan: "none")
    assert_equal %w[tremere ventrue ventrue_pre], ids(discipline: "dom")
    assert_equal %w[ventrue_pre], ids(discipline: "pre")
    assert_equal %w[ventrue], ids(archetype: "Ventrue (dom for)")
    assert_equal %w[ventrue_pre], ids(clan: "Ventrue", discipline: "pre")
  end

  test "options list years, archetype clans and tag disciplines present" do
    reset_strategy_config!
    make_deck("a", date: "2021-01-01", clan: "Ventrue", label: "Ventrue (dom)", tags: %w[dom])
    make_deck("b", date: "2023-06-01", clan: "Âncora", label: "Âncora", tags: [])
    make_deck("c", date: "2021-02-01", tags: %w[ANI])

    options = search.options
    assert_equal %i[years clans disciplines strategies], options.keys
    assert_equal({ years: [ 2023, 2021 ], clans: %w[Âncora Ventrue], disciplines: %w[ANI dom] }, options.except(:strategies))
    assert_equal %w[Bleed Combo Rush Toolbox Vote Wall], options[:strategies].map(&:name)
  end

  # --- TWDA-15 ---------------------------------------------------------------

  test "criteria keeps only the valid criteria given (TWDA-15)" do
    params = { "q" => "  ventrue  ", "event" => "", "player" => "Ana", "year" => "2021", "clan" => "Ventrue",
               "discipline" => "dom", "archetype" => "Ventrue (dom)", "card_id" => "abc", "card" => "Tupdog",
               "sort" => "name", "page" => "2", "unknown" => "x" }

    assert_equal({ "q" => "ventrue", "player" => "Ana", "year" => "2021", "clan" => "Ventrue", "discipline" => "dom",
                   "archetype" => "Ventrue (dom)", "card" => "Tupdog", "sort" => "name" }, search(params).criteria)
    assert_equal({ "card_id" => "7" }, search("card_id" => "7", "q" => [ "array" ]).criteria)
    assert_equal 200, search("q" => "x" * 300).criteria["q"].size
  end

  # --- query count -------------------------------------------------------------

  test "results and options use a constant number of queries for 1 and 60 decks" do
    make_deck("first", clan: "Ventrue", label: "Ventrue", tags: %w[dom])
    run = -> { s = search(q: "deck", clan: "Ventrue"); s.results.records.each { _1.event.country }; s.options }
    one = count_queries(&run)
    59.times { |i| make_deck("more#{i}", clan: "Ventrue", label: "Ventrue", tags: %w[dom]) }

    assert_equal one, count_queries(&run)
    assert_equal 50, search(q: "deck", clan: "Ventrue").results.records.size
  end

  # --- STRAT-06 ----------------------------------------------------------------

  test "STRAT-06 strategy filters by the effective category key, none by an empty one, absent by nothing" do
    reset_strategy_config!
    make_deck("b1").update!(auto_strategy: strategy("bleed"))
    make_deck("b2").update!(auto_strategy: strategy("bleed"))
    make_deck("w1").update!(auto_strategy: strategy("wall"))
    make_deck("n1")

    assert_equal %w[b1 b2], ids(strategy: "bleed")
    assert_equal 2, search(strategy: "bleed").results.total_count
    assert_equal %w[n1], ids(strategy: "none")
    assert_equal %w[b1 b2 n1 w1], ids
    assert_equal [], ids(strategy: "unknown")
    assert_equal({ "strategy" => "bleed" }, search(strategy: " bleed ").criteria)
  end

  test "STRAT-06 the options list every strategy by name, inactive and admin-created ones included" do
    reset_strategy_config!
    strategy("rush").update!(active: false)
    Strategy.create!(key: "ally", name: "Ally Swarm", kind: "combo")

    assert_equal [ "Ally Swarm", "Bleed", "Combo", "Rush", "Toolbox", "Vote", "Wall" ], search.options[:strategies].map(&:name)
  end
end
