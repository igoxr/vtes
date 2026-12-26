require "test_helper"

class Deck::SuggestionsTest < ActiveSupport::TestCase
  setup do
    # F5 tests run unweighted: the saved preference off is the F5 order and
    # evidence (STY-09). The style tests turn it on with `prioritize!`.
    @user = users(:one)
    @user.update!(prioritize_style: false)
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

  def prioritize!(value = true)
    @user.update!(prioritize_style: value)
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

  test "SRC-09 a retired card is no suggestion candidate, even with cards already in the deck listed" do
    Card.where(id: [ @abactor.id, @seed_library.id ]).update_all(retired_at: Time.current)

    assert_equal [ @ecrin, @ezra ].sort_by(&:id), cards.sort_by(&:id)
    assert_equal [ @ecrin, @seed_crypt, @ezra ].sort_by(&:id), cards("exclude_present" => "0").sort_by(&:id)
    # The retired seed still seeds: the deck keeps it.
    assert_equal 3, suggestions.base_total
  end

  test "SRC-09 a retired crypt card is no candidate with the legal groups filter on" do
    @deck.deck_cards.where(card: @seed_crypt).delete_all
    far = crypt(200_009, "Far", group: "6")
    twda("far", [ @seed_library, 1 ], [ far, 1 ])
    assert_includes cards("legal_groups" => "1"), far

    far.update!(retired_at: Time.current)

    assert_not_includes cards("legal_groups" => "1"), far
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

    assert_equal [ @ezra, twin_a, twin_b ], cards("section" => "crypt", "legal_groups" => "0") # groups 4 and 5 do not both fit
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

  test "pair ties on the unaccented seed name, so only the id splits Álfa from Alfa (SUG-14, G-01)" do
    candidate = library(100_072, "Empatada acento")
    accented = library(100_092, "Álfa")
    plain = library(100_093, "Alfa")
    named = Deck.create!(user: @user, name: "Acentos")
    named.deck_cards.create!(card: plain, quantity: 1)
    named.deck_cards.create!(card: accented, quantity: 1)
    twda("ua", [ plain, 1 ], [ candidate, 1 ])
    twda("ub", [ accented, 1 ], [ candidate, 1 ])

    assert_equal accented, suggestions({}, named).results.records.find { _1.card == candidate }.pair.seed
  end

  test "pair counts decks once even with several lines of the candidate and of the seed in one deck (SUG-02, G-03)" do
    candidate = library(100_073, "Duplicada")
    dup = twda("dup", [ @seed_library, 1 ], [ candidate, 1 ])
    dup.deck_cards.create!(card: candidate, external_card_id: 777_001, kind: "library", count: 1, position: 8, printed_name: "Dup a")
    dup.deck_cards.create!(card: @seed_library, external_card_id: 777_002, kind: "library", count: 1, position: 9, printed_name: "Dup b")

    pair = row(candidate).pair
    assert_equal @seed_library, pair.seed
    assert_equal 1, pair.together
    assert_equal 3, pair.seed_total # d1, d2 and dup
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

  test "other_pairs lists the remaining seeds by decks in common, each with its totals (USA-38, USA-41)" do
    candidate = library(100_074, "Três sementes")
    main, second, third = [ [ 100_095, "Zeta" ], [ 100_096, "Alfa" ], [ 100_097, "Beta" ] ].map { library(*_1) }
    deck = Deck.create!(user: @user, name: "Três")
    [ third, second, main ].each { deck.deck_cards.create!(card: _1, quantity: 1) }
    { main => 3, second => 1, third => 2 }.each do |seed, together|
      together.times { twda("o#{seed.id}-#{_1}", [ seed, 1 ], [ candidate, 1 ]) }
    end
    twda("o-solo", [ second, 1 ])

    found = suggestions({}, deck).results.records.find { _1.card == candidate }
    assert_equal [ main, 3, 3 ], found.pair.deconstruct
    assert_equal [ [ third, 2, 2 ], [ second, 1, 2 ] ], found.other_pairs.map(&:deconstruct)
  end

  test "tied other pairs go by the seed's normalized name, then its id (USA-41, SUG-14)" do
    candidate = library(100_075, "Empates")
    main = library(100_098, "Principal")
    beta = library(100_099, "Beta")
    accented = library(100_100, "Álfa")
    plain = library(100_101, "Alfa")
    deck = Deck.create!(user: @user, name: "Empates")
    [ main, beta, plain, accented ].each { deck.deck_cards.create!(card: _1, quantity: 1) }
    2.times { twda("em#{_1}", [ main, 1 ], [ candidate, 1 ]) }
    [ beta, plain, accented ].each { twda("e#{_1.id}", [ _1, 1 ], [ candidate, 1 ]) }

    found = suggestions({}, deck).results.records.find { _1.card == candidate }
    assert_equal main, found.pair.seed
    assert_equal [ accented, plain, beta ], found.other_pairs.map(&:seed)
  end

  test "a candidate with a single seed has no other pairs (USA-54)" do
    assert_empty row(@ecrin).other_pairs
  end

  test "all the pairs of a page cost the same queries as one candidate with one pair (USA-42)" do
    deck = Deck.create!(user: @user, name: "Muitos pares")
    seeds = [ [ 100_110, "Par A" ], [ 100_111, "Par B" ], [ 100_112, "Par C" ] ].map { library(*_1) }
    seeds.each { deck.deck_cards.create!(card: _1, quantity: 1) }
    twda("mp0", [ seeds.first, 1 ], [ library(107_000, "Mp 0"), 1 ])
    # Without the group filter, whose crypt reads may hit the query cache.
    params = { "legal_groups" => "0" }
    small = query_count { assert_equal 1, suggestions(params, deck).results.records.size }
    3.times { |i| twda("mp#{i + 1}", *seeds.map { [ _1, 1 ] }, [ library(107_001 + i, "Mp #{i + 1}"), 1 ]) }

    assert_queries_count(small) do
      records = suggestions(params, deck).results.records
      assert_equal 3, records.count { _1.other_pairs.size == 2 }
    end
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

  test "the legal groups filter is on by default and for invalid values (SUG-07, USA-05, USA-49)" do
    deck, by_group, other = group_case(%w[4], %w[2 6 ANY])
    kept = [ by_group["ANY"], other ].sort_by(&:id)

    assert_equal "1", suggestions({}, deck).criteria["legal_groups"]
    assert_equal kept, legal_cards(deck, {}).sort_by(&:id)
    assert_equal kept, legal_cards(deck, { "legal_groups" => "sim" }).sort_by(&:id)
    assert_equal "1", suggestions({ "legal_groups" => "sim" }, deck).criteria["legal_groups"]
  end

  test "legal_groups=0 lists the crypt candidates without the group filter (USA-06)" do
    deck, by_group, other = group_case(%w[4], %w[2 6])
    everything = [ *by_group.values, other ].sort_by(&:id)

    assert_equal everything, legal_cards(deck, { "legal_groups" => "0" }).sort_by(&:id)
    assert_equal "0", suggestions({ "legal_groups" => "0" }, deck).criteria["legal_groups"]
  end

  test "the illegal crypt notice needs the filter on, an illegal crypt and a section with crypt (USA-07)" do
    illegal, = group_case(%w[1 3], %w[2])
    legal, = group_case(%w[4 5], %w[2], n: 1)
    notice = ->(deck, params = {}) { suggestions(params, deck).illegal_crypt_notice? }

    assert notice.call(illegal)
    assert notice.call(illegal, { "section" => "all" })
    assert notice.call(illegal, { "section" => "crypt" })
    assert_not notice.call(illegal, { "section" => "library" })
    assert_not notice.call(illegal, { "legal_groups" => "0" })
    assert_not notice.call(legal)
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

  test "the owned filter is off by default and for invalid values (USA-08, USA-49)" do
    own(@abactor, 1)

    assert_equal "0", suggestions.criteria["only_owned"]
    assert_equal "0", suggestions("only_owned" => "sim").criteria["only_owned"]
    assert_equal [ @abactor, @ecrin, @ezra ], cards
    assert_equal cards("only_owned" => "0"), cards
    assert_equal cards("only_owned" => "0"), cards("only_owned" => "sim")
  end

  test "only_owned keeps the candidates the user owns in any printing, condition or language (USA-09)" do
    own(@abactor, 2, set_id: 1)
    own(@abactor, 1, set_id: 2)
    own(@ecrin, 1, set_id: 3, condition: "damaged", language: "pt")
    own(@ezra, 4, user: users(:two))

    assert_equal [ @abactor, @ecrin ], cards("only_owned" => "1")
    assert_equal 2, suggestions("only_owned" => "1").results.total_count
    assert_equal [ 3, 1 ], suggestions("only_owned" => "1").results.records.map(&:owned) # shown without the highlight (USA-11)
  end

  test "only_owned changes the count and the pages, never the base, support or frequency (USA-10)" do
    own(@ecrin, 1)
    filtered = suggestions("only_owned" => "1")

    assert_equal suggestions.base_total, filtered.base_total
    assert_equal [ row(@ecrin).support, row(@ecrin).frequency ],
      [ row(@ecrin, "only_owned" => "1").support, row(@ecrin, "only_owned" => "1").frequency ]
    assert_equal [ 1, Rational(1, 3) ], [ row(@ecrin, "only_owned" => "1").support, row(@ecrin, "only_owned" => "1").frequency ]
    assert_equal 3, suggestions.results.total_count
    assert_equal 1, filtered.results.total_count
    assert_empty filtered.results(page: 2).records
  end

  # --- Style weighting (F6) ---

  def clanned(id, name, clans:)
    card = crypt(id, name, group: "3")
    clans.each { card.card_clans.create!(clan: Clan.find_or_create_by!(name: _1)) }
    card
  end

  def typed(id, name, types:, disciplines: [])
    card = library(id, name)
    types.each { card.card_card_types.create!(card_type: CardType.find_or_create_by!(name: _1)) }
    disciplines.each_with_index do |name, group|
      discipline = Discipline.find_or_create_by!(name:) { _1.abbrev = name.downcase[0, 3] }
      card.card_discipline_requirements.create!(discipline:, group:)
    end
    card
  end

  # `count` TWDA decks holding the library seed and the card.
  def support(card, count)
    count.times { twda("s#{card.id}-#{_1}", [ @seed_library, 1 ], [ card, 1 ]) }
    card
  end

  # The owner's other deck. With @deck's seeds the profile is:
  # clan { Tremere 4 } over a crypt of 5; type { Action 4, Reaction 2 } and
  # discipline { Dominate 4, none 4 } over a library of 8.
  def build_profile
    style = Deck.create!(user: @user, name: "Estilo")
    style.deck_cards.create!(card: clanned(210_001, "Perfil Tremere", clans: [ "Tremere" ]), quantity: 4)
    style.deck_cards.create!(card: typed(110_001, "Perfil Action", types: [ "Action" ], disciplines: [ "Dominate" ]), quantity: 4)
    style.deck_cards.create!(card: typed(110_002, "Perfil Reaction", types: [ "Reaction" ]), quantity: 2)
  end

  def affinity(card, params = {})
    row(card, params).affinity
  end

  test "the saved preference decides the weighting and the style criterion (USA-03)" do
    build_profile
    tremere = support(clanned(210_050, "Candidata Tremere", clans: [ "Tremere" ]), 2)
    ventrue = support(clanned(210_051, "Candidata Ventrue", clans: [ "Ventrue" ]), 3)

    prioritize!(true)
    assert_equal "1", suggestions.criteria["style"]
    assert_equal [ tremere, ventrue, @ezra ], cards("section" => "crypt")
    assert_equal BigDecimal("1.25"), affinity(tremere).factor

    prioritize!(false)
    assert_equal "0", suggestions.criteria["style"]
    assert_equal [ ventrue, tremere, @ezra ], cards("section" => "crypt")
    assert_equal [ 3, Rational(3, 8) ], [ row(ventrue).support, row(ventrue).frequency ]
    assert_nil row(ventrue).affinity
  end

  test "the style parameter is ignored in both directions (USA-50)" do
    build_profile
    tremere = support(clanned(210_052, "Candidata Tremere", clans: [ "Tremere" ]), 2)
    ventrue = support(clanned(210_053, "Candidata Ventrue", clans: [ "Ventrue" ]), 3)

    prioritize!(true)
    assert_equal [ tremere, ventrue, @ezra ], cards("section" => "crypt", "style" => "0")

    prioritize!(false)
    assert_equal [ ventrue, tremere, @ezra ], cards("section" => "crypt", "style" => "1")
  end

  test "filters carry every criterion but style (USA-52)" do
    prioritize!(true)
    subject = suggestions("section" => "library", "style" => "0")

    assert_equal subject.criteria.except("style"), subject.filters
    assert_equal "library", subject.filters["section"]
    assert_not subject.filters.key?("style")
  end

  test "an empty profile stays neutral with the preference on: factor 1 and F5 order (USA-48, STY-04)" do
    stranger = users(:two)
    assert stranger.prioritize_style
    rows = Deck::Suggestions.new(@deck, stranger).results.records

    assert_equal [ @abactor, @ecrin, @ezra ], rows.map(&:card)
    assert(rows.all? { _1.affinity.factor == 1 && _1.affinity.comparable.empty? })
  end

  test "a profile-matching candidate with less support passes one with more; style=0 restores F5 (STY-07, STY-09)" do
    prioritize!
    build_profile
    tremere = support(clanned(210_010, "Candidata Tremere", clans: [ "Tremere" ]), 2)
    ventrue = support(clanned(210_011, "Candidata Ventrue", clans: [ "Ventrue" ]), 3)

    # 2 × 1.25 = 2.5 against 3 × 0.75 = 2.25; Ezra has no clan: 1 × 1.
    assert_equal [ tremere, ventrue, @ezra ], cards("section" => "crypt")
    prioritize!(false)
    assert_equal [ ventrue, tremere, @ezra ], cards("section" => "crypt")
  end

  test "equal weighted scores fall back to the F5 order: support, unaccented name, id (STY-07)" do
    prioritize!
    build_profile
    alpha = support(crypt(210_020, "Alpha", group: "3"), 3)                      # 3 × 1 = 3
    zulu = support(clanned(210_021, "Zulu", clans: [ "Ventrue" ]), 4)            # 4 × 0.75 = 3
    elan = support(clanned(210_022, "Élan", clans: [ "Tremere" ]), 2)            # 2 × 1.25 = 2.5
    ebon = support(clanned(210_023, "Ebon", clans: [ "Tremere" ]), 2)
    twin_b = support(clanned(210_025, "Twin", clans: [ "Tremere" ]), 2)
    twin_a = support(clanned(210_024, "Twin", clans: [ "Tremere" ]), 2)

    assert_equal [ zulu, alpha, ebon, elan, twin_a, twin_b, @ezra ], cards("section" => "crypt")
  end

  test "the factor is 0.75 with no bucket in the profile, 1.25 at the top of every dimension, 1.125 halfway (STY-10)" do
    prioritize!
    build_profile
    none = support(typed(110_010, "Nenhuma", types: [ "Combat" ], disciplines: [ "Potence" ]), 1)
    top = support(typed(110_011, "Topo", types: [ "Action" ], disciplines: [ "Dominate" ]), 1)
    half = support(typed(110_012, "Metade", types: [ "Reaction" ], disciplines: [ "Dominate" ]), 1)
    ventrue = support(clanned(210_030, "Ventrue", clans: [ "Ventrue" ]), 1)
    tremere = support(clanned(210_031, "Tremere", clans: [ "Tremere" ]), 1)

    assert_equal BigDecimal("0.75"), affinity(none).factor
    assert_equal BigDecimal("0.75"), affinity(ventrue).factor
    assert_equal BigDecimal("1.25"), affinity(top).factor
    assert_equal BigDecimal("1.25"), affinity(tremere).factor
    assert_equal BigDecimal("1.125"), affinity(half).factor # type 2/4, discipline 4/4: a = 3/4
  end

  test "the factor is 1 for crypt without a crypt profile and for everything with an empty profile (STY-04, STY-11)" do
    prioritize!
    # @deck's seeds alone: a clanless vampire and a library card with no requirement.
    assert_equal BigDecimal("1"), affinity(@ezra).factor
    assert_equal [], affinity(@ezra).comparable

    stranger = lambda do |value|
      users(:two).update!(prioritize_style: value)
      Deck::Suggestions.new(@deck, users(:two)).results.records
    end
    assert(stranger.call(true).all? { _1.affinity.factor == 1 && _1.affinity.comparable.empty? && _1.affinity.matches.empty? })
    assert_equal stranger.call(false).map(&:card), stranger.call(true).map(&:card)
  end

  test "the weighted order holds across pages and keeps the F5 total (R4)" do
    prioritize!
    build_profile
    50.times { |i| support(typed(111_000 + i, "Filler %02d" % i, types: [ "Combat" ], disciplines: [ "Potence" ]), 1) }
    promoted = support(typed(110_020, "Zz Topo", types: [ "Action" ], disciplines: [ "Dominate" ]), 1)
    library = { "section" => "library" }
    weighted = suggestions(library)
    prioritize!(false)
    plain = suggestions(library)

    assert_includes weighted.results(page: 1).records.map(&:card), promoted
    assert_includes plain.results(page: 2).records.map(&:card), promoted
    assert_equal plain.results.total_count, weighted.results.total_count
    both = weighted.results(page: 1).records + weighted.results(page: 2).records
    assert_equal weighted.results.total_count, both.map(&:card).uniq.size
    assert_equal both.map { _1.support * _1.affinity.factor }, both.map { _1.support * _1.affinity.factor }.sort.reverse
  end

  test "evidence is the same with style on and off; matches list the profile's shares (STY-08)" do
    prioritize!
    build_profile
    tremere = support(clanned(210_040, "Tremere", clans: [ "Tremere" ]), 1)
    ventrue = support(clanned(210_041, "Ventrue", clans: [ "Ventrue" ]), 1)
    half = support(typed(110_030, "Metade", types: [ "Reaction" ], disciplines: [ "Dominate" ]), 1)
    evidence = lambda do |value|
      prioritize!(value)
      suggestions.results.records.to_h { [ _1.card, [ _1.support, _1.frequency, _1.pair ] ] }
    end

    assert_equal evidence.call(false), evidence.call(true)
    assert_equal [ Deck::Suggestions::Match.new(dimension: "clan", bucket: "Tremere", share: Rational(4, 5)) ], affinity(tremere).matches
    assert_equal [ Deck::Suggestions::Match.new(dimension: "type", bucket: "Reaction", share: Rational(1, 4)),
      Deck::Suggestions::Match.new(dimension: "discipline", bucket: "Dominate", share: Rational(1, 2)) ], affinity(half).matches
    assert_equal [ "clan" ], affinity(ventrue).comparable
    assert_empty affinity(ventrue).matches
    assert_equal BigDecimal("0.75"), affinity(ventrue).factor
    assert_empty affinity(@ezra).comparable
    assert_equal BigDecimal("1"), affinity(@ezra).factor
  end

  test "style=0 never reads the profile and keeps the F5 queries; the style parameter is ignored (STY-09, USA-50)" do
    build_profile
    assert_nil row(@abactor).affinity
    assert_no_queries_match(/FROM "decks"|card_clans|card_card_types|card_discipline_requirements/) do
      # seeds?, base_total, count, page, best pair, pair seeds, seed totals
      assert_equal 7, query_count { suggestions("legal_groups" => "0").results.records }
    end
    assert_equal "0", suggestions("style" => "1").criteria["style"]
    prioritize!
    assert_equal "1", suggestions("style" => "0").criteria["style"]
  end

  test "style=1 costs a constant number of queries, whatever the candidates (SUG-12)" do
    prioritize!
    build_profile
    support(typed(110_040, "Com tipo", types: [ "Combat" ], disciplines: [ "Potence" ]), 1)
    small = query_count { suggestions("legal_groups" => "0").results.records }
    20.times { |i| support(typed(112_000 + i, "Extra %02d" % i, types: [ "Combat" ], disciplines: [ "Potence" ]), 1) }

    assert_queries_count(small) { assert_operator suggestions("legal_groups" => "0").results.records.size, :>, 20 }
  end

  test "weighted suggestions change no deck line nor deck (STY-13)" do
    prioritize!
    build_profile
    assert_no_changes -> { [ DeckCard.order(:id).pluck(:id, :quantity, :updated_at), Deck.order(:id).pluck(:updated_at) ] } do
      suggestions.results.records
    end
  end

  test "crypt candidates are neutral when the profile has no crypt at all (STY-11)" do
    library_only = Deck.create!(user: users(:two), name: "Só biblioteca")
    library_only.deck_cards.create!(card: library(100_095, "Só Master"), quantity: 3)
    rows = Deck::Suggestions.new(@deck, users(:two)).results.records.index_by(&:card)

    assert_equal BigDecimal("1"), rows[@ezra].affinity.factor
    assert_empty rows[@ezra].affinity.comparable
    assert_equal BigDecimal("1.25"), rows[@abactor].affinity.factor # discipline :none, the profile's top bucket
  end

  # Real round trips: with the query cache off, two equal reads count twice, so
  # the default filters can be bounded without `legal_groups=0`.
  def uncached_query_count(&block)
    ActiveRecord::Base.uncached { query_count(&block) }
  end

  test "with the default filters the queries do not grow with the candidates or their pairs (USA-42, STY-09, SUG-12)" do
    build_profile
    deck = Deck.create!(user: @user, name: "Padrão")
    seeds = [ crypt(220_000, "Semente cripta", group: "3"),
      *[ [ 120_000, "Semente A" ], [ 120_001, "Semente B" ], [ 120_002, "Semente C" ] ].map { library(*_1) } ]
    seeds.each { deck.deck_cards.create!(card: _1, quantity: 1) }
    # One candidate of each shape the affinity reads, each with a single pair.
    twda("def0", [ seeds.second, 1 ], [ clanned(220_001, "Candidata clã", clans: [ "Tremere" ]), 1 ],
      [ typed(120_010, "Candidata tipo", types: [ "Action" ], disciplines: [ "Dominate" ]), 1 ])
    measure = lambda do |preference|
      prioritize!(preference)
      records = nil
      count = uncached_query_count do
        subject = suggestions({}, deck)
        records = subject.results.records
        subject.illegal_crypt_notice?
      end
      [ count, records ]
    end
    small = [ false, true ].to_h do |preference|
      count, records = measure.call(preference)
      assert_equal [ 2, 0 ], [ records.size, records.sum { _1.other_pairs.size } ]
      [ preference, count ]
    end

    # 60 candidates, over a page: crypt of the groups that fit, and library.
    extra = 30.times.flat_map do |i|
      [ clanned(221_000 + i, "Extra cripta %02d" % i, clans: [ "Tremere" ]),
        typed(121_000 + i, "Extra biblioteca %02d" % i, types: [ "Action" ], disciplines: [ "Dominate" ]) ]
    end
    extra.select(&:crypt?).each_with_index { |card, i| card.update!(crypt_group: %w[2 3 4][i % 3]) }
    illegal = crypt(222_000, "Fora do grupo", group: "6")
    3.times { |i| twda("def#{i + 1}", *seeds.map { [ _1, 1 ] }, *[ *extra, illegal ].map { [ _1, 1 ] }) }

    assert_equal "1", suggestions({}, deck).criteria["legal_groups"]
    [ false, true ].each do |preference|
      count, records = measure.call(preference)
      assert_equal 50, records.size
      assert(records.all? { _1.other_pairs.size == 3 })
      assert_not_includes records.map(&:card), illegal
      assert_equal small.fetch(preference), count, "preference #{preference}"
    end

    prioritize!(false)
    assert_no_queries_match(/FROM "decks"|card_clans|card_card_types|card_discipline_requirements/) do
      uncached_query_count { suggestions({}, deck).results.records }
    end
  end

  test "LAY-68 per_page cuts the page after the current order and defaults to 50" do
    full = suggestions.results
    short = suggestions.results(per_page: 1)

    assert_equal [ 50, 50 ], [ full.per_page, Deck::Suggestions::PER_PAGE ]
    assert_operator full.records.size, :>, 1
    assert_equal [ full.records.first.card ], short.records.map(&:card)
    assert_equal [ 1, full.total_count ], [ short.per_page, short.total_count ]
    assert_equal full.records.drop(1).first.card, suggestions.results(page: 2, per_page: 1).records.first.card
    assert_equal full.total_count, short.total_pages
  end
end
