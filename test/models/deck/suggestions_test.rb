require "test_helper"

class Deck::SuggestionsTest < ActiveSupport::TestCase
  setup do
    @user = users(:one)
    @deck = Deck.create!(user: @user, name: "Deck A")
    @event = Twda::Event.create!(identity_key: "e", name: "Evento", date: "2022-05-01")

    @seed_library = library(100_001, "Seed One")
    @seed_crypt = crypt(200_001, "Seed Vampire", group: "3")
    @abactor = library(100_002, "Abactor")
    @ecrin = library(100_003, "Écrin")
    @ezra = crypt(200_002, "Ezra", group: "3")
    @deck.deck_cards.create!(card: @seed_library, quantity: 2)
    @deck.deck_cards.create!(card: @seed_crypt, quantity: 1)

    # Supporting decks: d1, d2 and d3 hold a seed; d4 holds none.
    twda("d1", [ @seed_library, 1 ], [ @abactor, 4 ], [ @ecrin, 1 ])
    twda("d2", [ @seed_library, 1 ], [ @seed_crypt, 1 ], [ @abactor, 1 ])
    twda("d3", [ @seed_crypt, 1 ], [ @ezra, 1 ])
    twda("d4", [ @abactor, 1 ], [ @ecrin, 1 ])
  end

  def library(id, name)
    Card.create!(id:, kind: :library, name:, card_type: "Master")
  end

  def crypt(id, name, group:)
    Card.create!(id:, kind: :crypt, name:, card_type: "Vampire", crypt_group: group)
  end

  def twda(external_id, *lines)
    deck = Twda::Deck.create!(external_id:, event: @event, name: "TWDA #{external_id}")
    lines.each_with_index do |(card, count), position|
      deck.deck_cards.create!(card:, external_card_id: card.id, kind: card.kind, count:, position:, printed_name: card.name)
    end
    deck
  end

  def suggestions(params = {}, deck = @deck)
    Deck::Suggestions.new(deck, @user, params)
  end

  def cards(params = {})
    suggestions(params).results.records.map(&:card)
  end

  def row(card, params = {})
    suggestions(params).results.records.find { _1.card == card }
  end

  # Statements the code issues (query-cache hits included), schema and transaction housekeeping aside.
  def query_count(&block)
    count = 0
    counter = ->(*, payload) { count += 1 unless %w[SCHEMA TRANSACTION].include?(payload[:name]) }
    ActiveSupport::Notifications.subscribed(counter, "sql.active_record", &block)
    count
  end

  test "only TWDA decks holding a seed support candidates and count in the base (SUG-01)" do
    assert_equal 3, suggestions.base_total
    assert_equal 2, row(@abactor).support
    assert_equal 1, row(@ecrin).support
  end

  test "a supporting deck counts once per candidate, whatever the copies or matching seeds (SUG-02)" do
    # d1 holds 4 copies of Abactor; d2 holds Abactor with both seeds; d1 gets a
    # second line resolved to Écrin (another source id).
    Twda::Deck.find_by!(external_id: "d1").deck_cards.create!(card: @ecrin, external_card_id: 888_888, kind: "library",
      count: 1, position: 8, printed_name: "Ecrin")
    assert_equal 2, row(@abactor).support
    assert_equal 1, row(@ecrin).support
    assert_equal 2, row(@seed_library, "exclude_present" => "0").support
  end

  test "frequency is support over the decks holding any seed (SUG-03)" do
    assert_equal Rational(2, 3), row(@abactor).frequency
    assert_equal Rational(1, 3), row(@ezra).frequency
  end

  test "candidates are ordered by support, then by unaccented name, then by id (SUG-03, SUG-14)" do
    assert_equal [ @abactor, @ecrin, @ezra ], cards
  end

  test "names equal once unaccented tie on the normalized name and fall back to id (SUG-03, SUG-14)" do
    plain = library(100_004, "Ecrin")
    Twda::Deck.find_by!(external_id: "d1").deck_cards.create!(card: plain, external_card_id: plain.id, kind: "library",
      count: 1, position: 7, printed_name: "Ecrin")

    assert_equal [ @abactor, @ecrin, plain, @ezra ], cards
  end

  test "crypt namesakes with the same support are ordered by id (SUG-14)" do
    twin_b = crypt(200_011, "Twin", group: "5")
    twin_a = crypt(200_010, "Twin", group: "4")
    twda("d5", [ @seed_crypt, 1 ], [ twin_b, 1 ], [ twin_a, 1 ])

    assert_equal [ @ezra, twin_a, twin_b ], cards("section" => "crypt")
  end

  test "the section filter keeps crypt, library or both; invalid means both (SUG-05)" do
    assert_equal [ @ezra ], cards("section" => "crypt")
    assert_equal [ @abactor, @ecrin ], cards("section" => "library")
    assert_equal [ @abactor, @ecrin, @ezra ], cards("section" => "all")
    assert_equal [ @abactor, @ecrin, @ezra ], cards("section" => "vampire")
    assert_equal "all", suggestions("section" => "vampire").criteria["section"]
  end

  test "cards already in the deck are left out by default and kept on request (SUG-06)" do
    assert_equal [ @abactor, @ecrin, @ezra ], cards
    assert_equal [ @abactor, @ecrin, @ezra ], cards("exclude_present" => "yes")
    assert_equal "1", suggestions("exclude_present" => "yes").criteria["exclude_present"]
    assert_equal [ @abactor, @seed_library, @seed_crypt, @ecrin, @ezra ], cards("exclude_present" => "0")
  end

  test "a deck without cards has no seeds and never reads the TWDA (SUG-09)" do
    empty = Deck.create!(user: @user, name: "Vazio")
    subject = suggestions({}, empty)

    assert_no_queries_match(/twda_deck_cards/) do
      assert_not subject.seeds?
      assert_equal 0, subject.base_total
      assert_empty subject.results.records
      assert_equal 0, subject.results.total_count
    end
  end

  test "seeds that no TWDA deck holds give an empty result without error (SUG-09)" do
    lonely = Deck.create!(user: @user, name: "Sem suporte")
    lonely.deck_cards.create!(card: library(100_050, "Nunca jogada"), quantity: 1)
    subject = suggestions({}, lonely)

    assert subject.seeds?
    assert_equal 0, subject.base_total
    assert_empty subject.results.records
  end

  test "the number of queries does not grow with the candidates (SUG-12)" do
    small = query_count { suggestions.results.records }
    20.times { |i| twda("x#{i}", [ @seed_library, 1 ], [ library(101_000 + i, "Extra #{i}"), 1 ]) }
    large = query_count { suggestions.results.records }

    assert_equal small, large
  end

  test "the pair is the seed found with the candidate in most decks (SUG-04)" do
    candidate = library(100_070, "Parceira")
    3.times { |i| twda("pa#{i}", [ @seed_library, 1 ], [ candidate, 1 ]) }
    twda("pb", [ @seed_crypt, 1 ], [ candidate, 1 ])

    pair = row(candidate).pair
    assert_equal @seed_library, pair.seed
    assert_equal 3, pair.together
    assert_equal 5, pair.seed_total # d1, d2 and the three new decks
  end

  test "a pair tie goes to the seed's normalized name, then to its id (SUG-14)" do
    candidate = library(100_071, "Empatada")
    zeta = library(100_090, "Zeta")
    alfa = library(100_091, "Álfa")
    named = Deck.create!(user: @user, name: "Nomes")
    named.deck_cards.create!(card: zeta, quantity: 1)
    named.deck_cards.create!(card: alfa, quantity: 1)
    twda("ta", [ zeta, 1 ], [ candidate, 1 ])
    twda("tb", [ alfa, 1 ], [ candidate, 1 ])
    assert_equal alfa, suggestions({}, named).results.records.find { _1.card == candidate }.pair.seed # name beats id

    twin_b = crypt(200_021, "Twin", group: "5")
    twin_a = crypt(200_020, "Twin", group: "4")
    twins = Deck.create!(user: @user, name: "Gêmeos")
    twins.deck_cards.create!(card: twin_b, quantity: 1)
    twins.deck_cards.create!(card: twin_a, quantity: 1)
    twda("tc", [ twin_b, 1 ], [ candidate, 1 ])
    twda("td", [ twin_a, 1 ], [ candidate, 1 ])

    pair = suggestions({}, twins).results.records.find { _1.card == candidate }.pair
    assert_equal twin_a, pair.seed
    assert_equal 1, pair.together
  end

  test "a seed shown as a candidate never pairs with itself (SUG-04)" do
    single = Deck.create!(user: @user, name: "Uma semente")
    single.deck_cards.create!(card: @seed_library, quantity: 1)
    alone = suggestions({ "exclude_present" => "0" }, single).results.records.find { _1.card == @seed_library }
    assert_nil alone.pair

    pair = row(@seed_library, "exclude_present" => "0").pair
    assert_equal @seed_crypt, pair.seed
    assert_equal 1, pair.together # d2
    assert_equal 2, pair.seed_total
  end

  test "pair queries do not grow with the page size (SUG-12)" do
    deck = Deck.create!(user: @user, name: "Página")
    seed = library(100_080, "Semente da página")
    deck.deck_cards.create!(card: seed, quantity: 1)
    twda("pg0", [ seed, 1 ], [ library(103_000, "Pg 0"), 1 ], [ library(103_001, "Pg 1"), 1 ])
    two = query_count { assert_equal 2, suggestions({}, deck).results.records.count(&:pair) }
    48.times { |i| twda("pg#{i + 1}", [ seed, 1 ], [ library(103_002 + i, "Pg #{i + 2}"), 1 ]) }
    fifty = query_count { assert_equal 50, suggestions({}, deck).results.records.count(&:pair) }

    assert_equal two, fifty
  end

  test "another user's private deck is not evidence (SUG-13)" do
    other = Deck.create!(user: users(:two), name: "Privado")
    other.deck_cards.create!(card: @seed_library, quantity: 1)
    other.deck_cards.create!(card: @ecrin, quantity: 1)

    assert_equal 3, suggestions.base_total
    assert_equal 1, row(@ecrin).support
  end

  test "the same corpus and filters give the same pages; pages split by 50 (SUG-14)" do
    51.times { |i| twda("p#{i}", [ @seed_library, 1 ], [ library(102_000 + i, "Page #{i}"), 1 ]) }
    subject = suggestions("section" => "library")

    assert_equal 53, subject.results.total_count
    assert_equal subject.results.records.map(&:card), suggestions("section" => "library").results.records.map(&:card)
    assert_equal 50, subject.results(page: 1).records.size
    assert_equal 3, subject.results(page: 2).records.size
    assert_empty subject.results(page: 3).records
    assert_equal subject.results(page: 1).records, subject.results(page: "0").records
  end

  test "unresolved TWDA lines are ignored, the resolved lines of the deck still count (SUG-15)" do
    deck = twda("u1", [ @ezra, 1 ])
    deck.deck_cards.create!(card: nil, external_card_id: 999_999, kind: "library", count: 1, position: 9, printed_name: "Fora do catálogo")
    unresolved_seed = twda("u2", [ @abactor, 1 ])
    unresolved_seed.deck_cards.create!(card: nil, external_card_id: 100_001, kind: "library", count: 1, position: 9, printed_name: "Seed One")

    # u1 has no seed, u2's seed line is unresolved: neither joins the base.
    assert_equal 3, suggestions.base_total
    twda("u3", [ @seed_crypt, 1 ], [ @ezra, 1 ]).deck_cards.create!(card: nil, external_card_id: 999_998, kind: "library",
      count: 1, position: 9, printed_name: "Outra fora")

    assert_equal 4, suggestions.base_total
    assert_equal 2, row(@ezra).support
    assert_not_includes cards("exclude_present" => "0").map(&:id), nil
  end

  test "new TWDA lines show up at once, with no refresh step (SUG-16)" do
    fresh = library(100_060, "Recém-chegada")
    twda("n1", [ @seed_library, 1 ], [ fresh, 1 ])

    assert_equal 1, row(fresh).support
    assert_equal 4, suggestions.base_total
  end

  # A deck whose crypt holds the given groups (and a library seed), and one
  # TWDA deck holding that seed with a crypt candidate of each group in
  # `candidates` plus a library candidate. Returns the candidates by group.
  # `n` keeps the ids of a second case in the same test apart.
  def group_case(deck_groups, candidates, n: 0)
    deck = Deck.create!(user: @user, name: "Grupos #{deck_groups.join('-')}")
    seed = library(104_000 + n, "Semente de grupo")
    deck.deck_cards.create!(card: seed, quantity: 1)
    deck_groups.each_with_index { |g, i| deck.deck_cards.create!(card: crypt(204_000 + 100 * n + i, "Na cripta #{g}", group: g), quantity: 1) }
    by_group = candidates.each_with_index.to_h { |g, i| [ g, crypt(205_000 + 100 * n + i, "Candidata G#{g}", group: g) ] }
    other = library(104_100 + n, "Candidata da biblioteca")
    twda("g#{n}", [ seed, 1 ], [ other, 1 ], *by_group.values.map { [ _1, 1 ] })
    [ deck, by_group, other ]
  end

  def legal_cards(deck, params = { "legal_groups" => "1" })
    suggestions(params, deck).results.records.map(&:card)
  end

  test "the legal groups filter keeps crypt candidates whose group fits the deck's (SUG-07)" do
    deck, by_group, other = group_case(%w[4], %w[2 3 4 5 6 ANY])
    kept = legal_cards(deck)

    assert_equal [ by_group["3"], by_group["4"], by_group["5"], by_group["ANY"], other ].sort_by(&:id), kept.sort_by(&:id)
    assert_equal 5, suggestions({ "legal_groups" => "1" }, deck).results.total_count
  end

  test "two consecutive groups keep only themselves and ANY (SUG-07)" do
    deck, by_group, other = group_case(%w[4 5], %w[3 4 5 6 ANY])

    assert_equal [ by_group["4"], by_group["5"], by_group["ANY"], other ].sort_by(&:id), legal_cards(deck).sort_by(&:id)
  end

  test "a crypt with no concrete group keeps every group (SUG-07)" do
    deck, by_group, other = group_case(%w[ANY], %w[1 3 7 ANY])
    assert_equal [ *by_group.values, other ].sort_by(&:id), legal_cards(deck).sort_by(&:id)

    no_crypt, no_crypt_groups, no_crypt_other = group_case([], %w[1 7], n: 1)
    assert_equal [ *no_crypt_groups.values, no_crypt_other ].sort_by(&:id), legal_cards(no_crypt).sort_by(&:id)
  end

  test "groups compare as numbers: 9 accepts 8 and 10, 1 refuses 10 (SUG-07)" do
    deck, by_group, other = group_case(%w[9], %w[8 10])
    assert_equal [ by_group["8"], by_group["10"], other ].sort_by(&:id), legal_cards(deck).sort_by(&:id)

    low, low_groups, low_other = group_case(%w[1], %w[10], n: 1)
    assert_not_includes legal_cards(low), low_groups["10"]
    assert_includes legal_cards(low), low_other
  end

  test "an already illegal deck keeps only ANY and library candidates, without error (SUG-07)" do
    deck, by_group, other = group_case(%w[1 3], %w[1 2 3 ANY])

    assert_equal [ by_group["ANY"], other ].sort_by(&:id), legal_cards(deck).sort_by(&:id)
  end

  test "the legal groups filter is off by default and for invalid values (SUG-07)" do
    deck, by_group, other = group_case(%w[4], %w[2 6])
    everything = [ *by_group.values, other ].sort_by(&:id)

    assert_equal everything, legal_cards(deck, {}).sort_by(&:id)
    assert_equal everything, legal_cards(deck, { "legal_groups" => "sim" }).sort_by(&:id)
    assert_equal "0", suggestions({ "legal_groups" => "sim" }, deck).criteria["legal_groups"]
  end

  def own(card, quantity, user: @user, set_id: 1, condition: "", language: "")
    set = CardSet.find_or_create_by!(vekn_id: set_id) { _1.abbrev = "Set#{set_id}" }
    printing = Printing.find_or_create_by!(card:, card_set: set)
    CollectionItem.create!(user:, printing:, quantity:, condition:, language:)
  end

  test "owned copies add up over every printing of the candidate, for the user only (SUG-08)" do
    own(@abactor, 2, set_id: 1)
    own(@abactor, 3, set_id: 2, condition: "lightly_played")
    own(@ecrin, 7, user: users(:two))

    assert_equal 5, row(@abactor, "owned" => "1").owned
    assert_equal 0, row(@ecrin, "owned" => "1").owned
    assert_equal 0, row(@ezra, "owned" => "1").owned
  end

  test "owned copies are left out when the highlight is off or invalid (SUG-08)" do
    own(@abactor, 2)

    assert_nil row(@abactor).owned
    assert_nil row(@abactor, "owned" => "talvez").owned
  end

  test "the highlight never changes the candidates, their order or the counts (SUG-08)" do
    own(@ezra, 1)
    with = suggestions("owned" => "1").results
    without = suggestions("owned" => "0").results

    assert_equal without.records.map { [ _1.card, _1.support, _1.frequency, _1.pair ] },
      with.records.map { [ _1.card, _1.support, _1.frequency, _1.pair ] }
    assert_equal without.total_count, with.total_count
  end

  test "the highlight costs one query whatever the page size, and none when off (SUG-12)" do
    deck = Deck.create!(user: @user, name: "Coleção")
    seed = library(100_085, "Semente da coleção")
    deck.deck_cards.create!(card: seed, quantity: 1)
    twda("cl0", [ seed, 1 ], [ library(106_000, "Cl 0"), 1 ], [ library(106_001, "Cl 1"), 1 ])
    count = ->(owned) { query_count { suggestions({ "owned" => owned }, deck).results.records } }
    cost = -> { count.call("1") - count.call("0") }

    assert_equal 1, cost.call
    48.times { |i| twda("cl#{i + 1}", [ seed, 1 ], [ library(106_002 + i, "Cl #{i + 2}"), 1 ]) }
    assert_equal 1, cost.call
    assert_no_queries_match(/collection_items/) { suggestions({ "owned" => "0" }, deck).results.records }
  end
end
