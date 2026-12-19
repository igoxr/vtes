require "test_helper"

class Strategy::ClassifierTest < ActiveSupport::TestCase
  Fact = Strategy::CardFacts::Fact

  setup { reset_strategy_config! }

  # Library cards that each score one point per copy for one seeded strategy.
  FACTS = {
    1 => Fact.new(id: 1, kind: "library", card_type: "Action", text: "+1 bleed.", banned: nil, clans: [], disciplines: [], titles: []),
    2 => Fact.new(id: 2, kind: "library", card_type: "Political Action", text: "", banned: nil, clans: [], disciplines: [], titles: []),
    3 => Fact.new(id: 3, kind: "library", card_type: "Reaction", text: "", banned: nil, clans: [], disciplines: [], titles: []),
    4 => Fact.new(id: 4, kind: "library", card_type: "Combat", text: "", banned: nil, clans: [], disciplines: [], titles: []),
    9 => Fact.new(id: 9, kind: "library", card_type: "Master", text: "", banned: nil, clans: [], disciplines: [], titles: [])
  }.freeze
  CARD_IDS = { bleed: 1, vote: 2, wall: 3, rush: 4, filler: 9 }.freeze

  def classify(**copies)
    lines = copies.map { |name, count| [ CARD_IDS.fetch(name), "library", count ] }
    Strategy::Classifier.new(Strategy::Config.load).call(Strategy::Evidence.new(lines:, facts: FACTS))
  end

  test "STRAT-03 the strategy with the most points wins" do
    assert_equal strategy("bleed"), classify(bleed: 20, vote: 12, filler: 18)
    assert_equal strategy("rush"), classify(rush: 25, wall: 11, filler: 14)
  end

  test "STRAT-03 an exact tie follows the configured order Vote, Bleed, Wall, Rush" do
    assert_equal strategy("vote"), classify(bleed: 15, vote: 15, filler: 20)
    assert_equal strategy("bleed"), classify(bleed: 12, wall: 12, rush: 12, filler: 14)
    assert_equal strategy("wall"), classify(wall: 12, rush: 12, filler: 26)
  end

  test "STRAT-03 a leader within 1.25x of a qualified runner-up is Toolbox, just above it is the leader" do
    assert_equal strategy("toolbox"), classify(bleed: 15, vote: 12, filler: 23)
    assert_equal strategy("bleed"), classify(bleed: 16, vote: 12, filler: 22)
  end

  test "STRAT-03 a runner-up that did not qualify is never the second best" do
    # Vote has 13 points, over the minimum but under 0.20 x 70 = 14; within the margin it would make Toolbox.
    assert_equal strategy("bleed"), classify(bleed: 15, vote: 13, filler: 42)
  end

  test "STRAT-03 an inactive Toolbox leaves the leader" do
    strategy("toolbox").update!(active: false)

    assert_equal strategy("bleed"), classify(bleed: 15, vote: 12, filler: 23)
  end

  test "STRAT-03 the Toolbox margin comes from the settings" do
    Strategy::Setting.current.update!(toolbox_margin: 0)
    assert_equal strategy("bleed"), classify(bleed: 15, vote: 12, filler: 23)

    Strategy::Setting.current.update!(toolbox_margin: 1)
    assert_equal strategy("toolbox"), classify(bleed: 24, vote: 12, filler: 14)
  end

  test "STRAT-03 the tie-break order comes from the configuration" do
    strategy("vote").update!(tie_break_position: 9)

    assert_equal strategy("bleed"), classify(bleed: 15, vote: 15, filler: 20)
  end

  # --- STRAT-01 / STRAT-02 / STRAT-15 -----------------------------------------

  def fact(id, kind: "library", card_type: "Master", text: "", clans: [], disciplines: [], titles: [])
    Fact.new(id:, kind:, card_type:, text:, banned: nil, clans:, disciplines:, titles:)
  end

  # `lines` are [card_id_or_nil, kind, count]; facts are FACTS plus `extra`.
  def run_lines(lines, extra = [], config: Strategy::Config.load)
    facts = FACTS.merge(extra.index_by(&:id))
    Strategy::Classifier.new(config).call(Strategy::Evidence.new(lines:, facts:))
  end

  def combo_signature(strategy: strategy("combo"), position: 1, groups: [ { 50 => 1 } ], crypt: [], active: true)
    signature = strategy.combo_signatures.create!(name: "Sig #{SecureRandom.hex(3)}", position:, active:)
    groups.each.with_index(1) do |cards, group|
      cards.each { |card_id, min_quantity| signature.signature_cards.create!(card_id:, min_quantity:, alternative_group: group) }
    end
    crypt.each { |kind, value| signature.crypt_requirements.create!(kind:, value:) }
    signature
  end

  test "STRAT-01 text signals are case-insensitive regex substrings without anchors or word boundaries" do
    cards = [ fact(11, text: "Unlocked: +2 BLEEDING strength."), fact(12, text: "Strike: Rushing in"),
              fact(13, text: "this is not an intercept-free card") ]

    assert_equal strategy("bleed"), run_lines([ [ 11, "library", 10 ], [ 9, "library", 40 ] ], cards)
    assert_equal strategy("rush"), run_lines([ [ 12, "library", 10 ], [ 9, "library", 40 ] ], cards)
    assert_equal strategy("wall"), run_lines([ [ 13, "library", 10 ], [ 9, "library", 40 ] ], cards)
  end

  test "STRAT-01 type signals are case-insensitive substrings of the card type" do
    cards = [ fact(14, card_type: "Action Modifier/REACTION"), fact(15, card_type: "POLITICAL ACTION"), fact(16, card_type: "Combat/Reaction") ]

    assert_equal strategy("wall"), run_lines([ [ 14, "library", 10 ], [ 9, "library", 40 ] ], cards)
    assert_equal strategy("vote"), run_lines([ [ 15, "library", 10 ], [ 9, "library", 40 ] ], cards)
    # Combat/Reaction scores one point each for Rush and Wall: an exact tie goes to Wall.
    assert_equal strategy("wall"), run_lines([ [ 16, "library", 10 ], [ 9, "library", 40 ] ], cards)
  end

  test "STRAT-01 each copy scores the signal weight and a card scores every signal it matches" do
    both = fact(17, card_type: "Political Action", text: "Call a referendum")
    # 5 copies x (type + text) = 10 points: the minimum.
    assert_equal strategy("vote"), run_lines([ [ 17, "library", 5 ], [ 9, "library", 45 ] ], [ both ])
    assert_nil run_lines([ [ 17, "library", 4 ], [ 9, "library", 36 ] ], [ both ])

    strategy("bleed").signals.first.update!(weight: 2)
    assert_equal strategy("bleed"), run_lines([ [ 1, "library", 5 ], [ 9, "library", 45 ] ])
  end

  test "STRAT-01 crypt lines never score" do
    bleeder = fact(18, kind: "crypt", card_type: "Vampire", text: "+1 bleed. Bleed bleed bleed.")

    assert_nil run_lines([ [ 18, "crypt", 12 ], [ 9, "library", 40 ] ], [ bleeder ])
  end

  test "STRAT-01 the classifier uses the persisted active strategies and signals of the current load" do
    assert_nil run_lines([ [ 9, "library", 40 ] ])
    strategy("rush").signals.create!(source: "type", pattern: "master", weight: 1)
    assert_equal strategy("rush"), run_lines([ [ 9, "library", 40 ] ])

    strategy("rush").update!(active: false)
    assert_nil run_lines([ [ 9, "library", 40 ] ])
  end

  test "STRAT-02 the ratio divides by every library copy, unresolved copies included" do
    # 17 points over 90 copies (81 resolved) is under 0.20; over the 81 resolved it would pass.
    assert_nil run_lines([ [ 1, "library", 17 ], [ 9, "library", 64 ], [ nil, "library", 9 ] ])
    assert_equal strategy("bleed"), run_lines([ [ 1, "library", 18 ], [ 9, "library", 63 ], [ nil, "library", 9 ] ])
  end

  test "STRAT-02 a strategy needs the minimum points as well as the ratio" do
    assert_nil run_lines([ [ 1, "library", 9 ], [ 9, "library", 31 ] ])
    assert_equal strategy("bleed"), run_lines([ [ 1, "library", 10 ], [ 9, "library", 40 ] ])
  end

  test "STRAT-02 resolved coverage under the configured 0.90 gives no category" do
    assert_nil run_lines([ [ 1, "library", 30 ], [ 9, "library", 59 ], [ nil, "library", 11 ] ])
    assert_equal strategy("bleed"), run_lines([ [ 1, "library", 30 ], [ 9, "library", 60 ], [ nil, "library", 10 ] ])

    Strategy::Setting.current.update!(min_coverage: BigDecimal("0.89"))
    assert_equal strategy("bleed"), run_lines([ [ 1, "library", 30 ], [ 9, "library", 59 ], [ nil, "library", 11 ] ])
  end

  test "STRAT-02 an empty library or no qualified strategy gives no category" do
    vampire = fact(19, kind: "crypt", card_type: "Vampire")

    assert_nil run_lines([ [ 19, "crypt", 12 ] ], [ vampire ])
    assert_nil run_lines([])
    assert_nil run_lines([ [ 9, "library", 90 ] ])
  end

  test "STRAT-02 a complete 59-card library is classified: no 60-copy floor" do
    assert_equal strategy("bleed"), run_lines([ [ 1, "library", 20 ], [ 9, "library", 39 ] ])
  end

  test "STRAT-02 a Combo signature match bypasses score and coverage" do
    combo_signature(groups: [ { 50 => 1 } ])
    key = fact(50)

    assert_equal strategy("combo"), run_lines([ [ 50, "library", 1 ], [ nil, "library", 89 ] ], [ key ])
  end

  test "STRAT-15 a matching Combo signature wins over a qualified score strategy" do
    combo_signature(groups: [ { 50 => 2 } ])
    key = fact(50)
    lines = [ [ 1, "library", 30 ], [ 9, "library", 58 ] ]

    assert_equal strategy("bleed"), run_lines(lines + [ [ 50, "library", 1 ] ], [ key ])
    assert_equal strategy("combo"), run_lines(lines + [ [ 50, "library", 2 ] ], [ key ])
  end

  test "STRAT-15 every group needs one of its alternatives with the minimum quantity" do
    combo_signature(groups: [ { 50 => 1 }, { 51 => 3, 52 => 1 } ])
    cards = [ fact(50), fact(51), fact(52) ]

    assert_nil run_lines([ [ 50, "library", 1 ], [ 51, "library", 2 ] ], cards)
    assert_equal strategy("combo"), run_lines([ [ 50, "library", 1 ], [ 51, "library", 3 ] ], cards)
    assert_equal strategy("combo"), run_lines([ [ 50, "library", 1 ], [ 52, "library", 1 ] ], cards)
    assert_nil run_lines([ [ 52, "library", 1 ] ], cards)
  end

  test "STRAT-15 crypt requirements need a resolved crypt card meeting any one of them, ignoring case" do
    combo_signature(groups: [ { 50 => 1 } ], crypt: [ [ "clan", "Malkavian" ], [ "discipline", "dom" ] ])
    library = [ [ 50, "library", 1 ] ]
    cards = [ fact(50), fact(60, kind: "crypt", clans: [ "malkavian" ]), fact(61, kind: "crypt", disciplines: [ "DOM" ]),
              fact(62, kind: "crypt", clans: [ "Toreador" ], disciplines: [ "aus" ]) ]

    assert_equal strategy("combo"), run_lines(library + [ [ 60, "crypt", 1 ] ], cards)
    assert_equal strategy("combo"), run_lines(library + [ [ 61, "crypt", 1 ] ], cards)
    assert_nil run_lines(library + [ [ 62, "crypt", 1 ] ], cards)
    assert_nil run_lines(library + [ [ nil, "crypt", 1 ] ], cards)
  end

  test "STRAT-15 signatures are tried in position order across active combo strategies, skipping inactive ones" do
    other = Strategy.create!(key: "combo_b", name: "Combo B", kind: "combo")
    combo_signature(position: 2, groups: [ { 50 => 1 } ])
    combo_signature(strategy: other, position: 1, groups: [ { 50 => 1 } ])
    lines = [ [ 50, "library", 1 ] ]
    cards = [ fact(50) ]

    assert_equal other, run_lines(lines, cards)
    other.update!(active: false)
    assert_equal strategy("combo"), run_lines(lines, cards)
    strategy("combo").combo_signatures.update_all(active: false)
    assert_nil run_lines(lines, cards)
  end

  # --- the six seeded signatures (STRAT-16..21) ------------------------------------

  def library_of(*ids) = ids.map { [ _1, "library", 1 ] }

  def crypt(id, card_type: "Vampire", **traits) = fact(id, kind: "crypt", card_type:, **traits)

  # Every card ID used as a library fact, so the lines resolve.
  def seeded(lines, crypt_facts = [])
    library = lines.filter_map { |id, kind, _| fact(id) if id && kind == "library" }
    run_lines(lines, library + crypt_facts)
  end

  test "STRAT-16 Chameleon needs the card and a resolved Baron, vampire or Imbued" do
    baron = crypt(70, titles: [ "Baron" ])
    imbued_baron = crypt(71, card_type: "Imbued", titles: [ "baron" ])
    prince = crypt(72, titles: [ "Prince" ])

    assert_equal strategy("combo"), seeded(library_of(100320) + [ [ 70, "crypt", 1 ] ], [ baron ])
    assert_equal strategy("combo"), seeded(library_of(100320) + [ [ 71, "crypt", 1 ] ], [ imbued_baron ])
    assert_nil seeded(library_of(100320) + [ [ 72, "crypt", 1 ] ], [ prince ])
    assert_nil seeded([ [ 70, "crypt", 1 ] ], [ baron ])
  end

  test "STRAT-17 Baltimore Purge needs the card and any resolved crypt card, vampire or Imbued" do
    assert_equal strategy("combo"), seeded(library_of(100128) + [ [ 73, "crypt", 1 ] ], [ crypt(73) ])
    assert_equal strategy("combo"), seeded(library_of(100128) + [ [ 74, "crypt", 1 ] ], [ crypt(74, card_type: "Imbued") ])
    assert_nil seeded(library_of(100128) + [ [ nil, "crypt", 1 ] ])
    assert_nil seeded([ [ 73, "crypt", 1 ] ], [ crypt(73) ])
  end

  test "STRAT-18 Nergal Beast needs Call the Great Beast and a resolved Nergal" do
    assert_equal strategy("combo"), seeded(library_of(100280) + [ [ 201048, "crypt", 1 ] ], [ crypt(201048) ])
    assert_equal strategy("combo"), seeded(library_of(100280) + [ [ 201049, "crypt", 1 ] ], [ crypt(201049) ])
    assert_nil seeded(library_of(100280) + [ [ 201050, "crypt", 1 ] ], [ crypt(201050) ])
    assert_nil seeded([ [ 201048, "crypt", 1 ] ], [ crypt(201048) ])
  end

  test "STRAT-19 Cybelotron needs its four cards, one capacity Master and a resolved Cybele" do
    cybele = [ [ 200305, "crypt", 1 ] ]
    pieces = [ 100280, 101143, 101832, 102044 ]
    with = ->(*ids) { seeded(library_of(*ids) + cybele, [ crypt(200305) ]) }

    assert_equal strategy("combo"), with.call(*pieces, 100114)
    assert_equal strategy("combo"), with.call(*pieces, 102277)
    assert_nil with.call(*pieces)
    pieces.each { |missing| assert_nil with.call(*(pieces - [ missing ]), 100572), "without #{missing}" }
    assert_nil seeded(library_of(*pieces, 100114) + [ [ 201000, "crypt", 1 ] ], [ crypt(201000) ])
  end

  test "STRAT-20 Madness Reversal needs both cards and a resolved Malkavian or Malkavian antitribu" do
    pair = library_of(101139, 101629)

    assert_equal strategy("combo"), seeded(pair + [ [ 75, "crypt", 1 ] ], [ crypt(75, clans: [ "Malkavian" ]) ])
    assert_equal strategy("combo"), seeded(pair + [ [ 76, "crypt", 1 ] ], [ crypt(76, clans: [ "Malkavian antitribu" ]) ])
    assert_nil seeded(pair + [ [ 77, "crypt", 1 ] ], [ crypt(77, clans: [ "Toreador" ]) ])
    assert_nil seeded(library_of(101139) + [ [ 75, "crypt", 1 ] ], [ crypt(75, clans: [ "Malkavian" ]) ])
    assert_nil seeded(library_of(101629) + [ [ 75, "crypt", 1 ] ], [ crypt(75, clans: [ "Malkavian" ]) ])
  end

  test "STRAT-21 Spirit Marionette needs Heidelberg Castle and a resolved crypt card with Dominate or Obeah" do
    pair = library_of(101848, 100908)

    assert_equal strategy("combo"), seeded(pair + [ [ 78, "crypt", 1 ] ], [ crypt(78, disciplines: [ "DOM" ]) ])
    assert_equal strategy("combo"), seeded(pair + [ [ 79, "crypt", 1 ] ], [ crypt(79, card_type: "Imbued", disciplines: [ "obe" ]) ])
    assert_nil seeded(pair + [ [ 80, "crypt", 1 ] ], [ crypt(80, disciplines: [ "aus" ]) ])
    assert_nil seeded(library_of(101848) + [ [ 78, "crypt", 1 ] ], [ crypt(78, disciplines: [ "dom" ]) ])
  end
end
