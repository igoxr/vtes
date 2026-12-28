require "test_helper"

class Twda::StrategyClassificationTest < ActiveSupport::TestCase
  Fact = Strategy::CardFacts::Fact

  setup do
    reset_strategy_config!
    @ban_years = {}
  end

  def fact(id, kind: "library", card_type: "Master", text: "", banned: nil, titles: [])
    @ban_years[id] = banned.presence&.to_i
    Fact.new(id:, kind:, card_type:, text:, clans: [], disciplines: [], titles:)
  end

  def classify(lines, facts, event_date, bans: {})
    banlist = Banlist.new
    facts.each { |fact| banlist.entries.build(card_id: fact.id, banned_year: @ban_years[fact.id]) if @ban_years[fact.id] }
    bans.each { |card_id, (banned_year, lifted_year)| banlist.entries.build(card_id:, banned_year:, lifted_year:) }
    Twda::StrategyClassification.new(config: Strategy::Config.load, facts: facts.index_by(&:id), banlist:)
                                .call(lines: lines.map { |card_id, kind, count| { card_id:, kind:, count: } }, event_date:)
  end

  # 20 bleed copies over 40: Bleed when nothing is banned.
  def bleed_deck(banned: nil, crypt_banned: nil)
    facts = [ fact(1, text: "+1 bleed"), fact(2, banned:), fact(3, kind: "crypt", card_type: "Vampire", banned: crypt_banned) ]
    [ [ [ 1, "library", 20 ], [ 2, "library", 20 ], [ 3, "crypt", 12 ] ], facts ]
  end

  test "STRAT-33 a library card banned in a year before the event leaves the deck without a category" do
    assert_nil classify(*bleed_deck(banned: "2020"), Date.new(2021, 1, 1))
    assert_equal strategy("bleed").id, classify(*bleed_deck, Date.new(2021, 1, 1))
  end

  test "STRAT-33 a crypt card banned before the event year excludes the deck too" do
    assert_nil classify(*bleed_deck(crypt_banned: "1995"), Date.new(2010, 6, 1))
  end

  test "STRAT-33 a card banned in the event year itself does not exclude" do
    assert_equal strategy("bleed").id, classify(*bleed_deck(banned: "2021"), Date.new(2021, 12, 31))
    assert_equal strategy("bleed").id, classify(*bleed_deck(banned: "2022"), Date.new(2021, 12, 31))
  end

  test "STRAT-33 a card with an empty banned value never excludes" do
    assert_equal strategy("bleed").id, classify(*bleed_deck(banned: nil), Date.new(2030, 1, 1))
    assert_equal strategy("bleed").id, classify(*bleed_deck(banned: ""), Date.new(2030, 1, 1))
  end

  test "FMT-24 a ban counts only between the ban year and the year before it was lifted" do
    lines, facts = bleed_deck

    assert_nil classify(lines, facts, Date.new(2021, 1, 1), bans: { 2 => [ 2020, nil ] })
    assert_equal strategy("bleed").id, classify(lines, facts, Date.new(2020, 12, 31), bans: { 2 => [ 2020, nil ] })
    assert_nil classify(lines, facts, Date.new(2024, 6, 1), bans: { 2 => [ 2020, 2025 ] })
    assert_equal strategy("bleed").id, classify(lines, facts, Date.new(2025, 6, 1), bans: { 2 => [ 2020, 2025 ] })
    assert_equal strategy("bleed").id, classify(lines, facts, Date.new(2030, 1, 1), bans: { 2 => [ 2020, 2025 ] })
  end

  test "STRAT-33 the ban exclusion comes before a Combo signature" do
    purge = [ [ 100128, "library", 1 ], [ 3, "crypt", 1 ] ]
    facts = [ fact(100128), fact(3, kind: "crypt", card_type: "Vampire") ]
    assert_equal strategy("combo").id, classify(purge, facts, Date.new(2021, 1, 1))

    banned = [ fact(100128, banned: "2008"), fact(3, kind: "crypt", card_type: "Vampire") ]
    assert_nil classify(purge, banned, Date.new(2021, 1, 1))
  end
end
