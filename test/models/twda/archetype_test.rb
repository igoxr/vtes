require "test_helper"

class Twda::ArchetypeTest < ActiveSupport::TestCase
  NONE = { clan: nil, tags: [], label: nil }.freeze

  # lines: [[card_id, count]]; clans/disciplines: { card_id => [..] }.
  def classify(lines, clans: {}, disciplines: {})
    Twda::Archetype.call(lines, clans_by_card: clans, disciplines_by_card: disciplines)
  end

  # --- TWDA-19: dominant clan ---------------------------------------------

  test "the dominant clan is the one with most crypt copies, not most distinct cards (TWDA-19)" do
    lines = [ [ 1, 1 ], [ 2, 1 ], [ 3, 1 ], [ 4, 5 ] ]
    clans = { 1 => [ "Tremere" ], 2 => [ "Tremere" ], 3 => [ "Tremere" ], 4 => [ "Ventrue" ] }

    assert_equal "Ventrue", classify(lines, clans:)[:clan]
  end

  test "a 6x6 tie goes to the normalized clan name (TWDA-19)" do
    lines = [ [ 1, 6 ], [ 2, 6 ] ]

    assert_equal "Tremere", classify(lines, clans: { 1 => [ "Ventrue" ], 2 => [ "Tremere" ] })[:clan]
    assert_equal "Tremere", classify(lines, clans: { 1 => [ "Tremere" ], 2 => [ "Ventrue" ] })[:clan]
  end

  test "the tie-break ignores case and accents of the clan name (TWDA-19)" do
    lines = [ [ 1, 4 ], [ 2, 4 ] ]

    # Plain byte order would put "Zeta" before "ábaco"; normalized, "abaco" < "zeta".
    assert_equal "ábaco", classify(lines, clans: { 1 => [ "Zeta" ], 2 => [ "ábaco" ] })[:clan]
    assert_equal "brujah", classify(lines, clans: { 1 => [ "Gangrel" ], 2 => [ "brujah" ] })[:clan]
  end

  test "a multi-clan card counts its copies for each of its clans (TWDA-19)" do
    lines = [ [ 1, 3 ], [ 2, 4 ], [ 3, 2 ] ]
    clans = { 1 => [ "Brujah", "Gangrel" ], 2 => [ "Gangrel" ], 3 => [ "Brujah" ] }

    # Gangrel 3 + 4 = 7 beats Brujah 3 + 2 = 5; without the shared card Brujah would not reach 5.
    assert_equal "Gangrel", classify(lines, clans:)[:clan]
    assert_equal "Brujah", classify([ [ 1, 3 ], [ 3, 2 ] ], clans:)[:clan]
  end

  # --- TWDA-19: discipline tags --------------------------------------------

  test "a discipline in exactly half of the dominant clan's copies is a tag; below half is not (TWDA-19)" do
    lines = [ [ 1, 4 ], [ 2, 4 ], [ 3, 3 ] ]
    clans = { 1 => [ "Ventrue" ], 2 => [ "Ventrue" ], 3 => [ "Ventrue" ] }
    disciplines = { 1 => [ "dom" ], 2 => [ "for" ], 3 => [ "pre" ] }

    result = classify(lines, clans:, disciplines:)

    # total 11: dom 4 and for 4 (8 < 11) are not tags; dom+for on one card would be.
    assert_equal [], result[:tags]

    half = classify([ [ 1, 3 ], [ 2, 3 ] ], clans:, disciplines:)
    assert_equal %w[dom for], half[:tags]
  end

  test "with an odd total of 7 copies, 3 is below half and 4 is a tag (TWDA-19)" do
    lines = [ [ 1, 3 ], [ 2, 4 ] ]
    clans = { 1 => [ "Malkavian" ], 2 => [ "Malkavian" ] }
    disciplines = { 1 => [ "aus" ], 2 => [ "obf" ] }

    assert_equal %w[obf], classify(lines, clans:, disciplines:)[:tags]
  end

  test "inferior and superior disciplines count the same (TWDA-19)" do
    lines = [ [ 1, 2 ], [ 2, 2 ] ]
    clans = { 1 => [ "Toreador" ], 2 => [ "Toreador" ] }
    # The caller passes abbreviations regardless of level; one card superior, one inferior.
    disciplines = { 1 => [ "aus", "cel" ], 2 => [ "cel", "pre" ] }

    assert_equal %w[aus cel pre], classify(lines, clans:, disciplines:)[:tags]
  end

  test "cards of other clans count neither in the numerator nor in the total (TWDA-19)" do
    lines = [ [ 1, 5 ], [ 2, 5 ], [ 3, 4 ] ]
    clans = { 1 => [ "Ventrue" ], 2 => [ "Ventrue" ], 3 => [ "Tremere" ] }
    disciplines = { 1 => [ "dom" ], 2 => [ "for" ], 3 => [ "dom", "for", "tha" ] }

    result = classify(lines, clans:, disciplines:)

    # Ventrue total is 10: dom 5 and for 5 are tags; tha (Tremere only) is not.
    assert_equal "Ventrue", result[:clan]
    assert_equal %w[dom for], result[:tags]
  end

  test "tags are sorted alphabetically by abbreviation, ignoring case, and form the label (TWDA-19)" do
    lines = [ [ 1, 6 ] ]
    clans = { 1 => [ "Ventrue" ] }
    disciplines = { 1 => [ "PRE", "dom", "FOR" ] }

    result = classify(lines, clans:, disciplines:)

    assert_equal %w[dom FOR PRE], result[:tags]
    assert_equal "Ventrue (dom FOR PRE)", result[:label]
  end

  test "a dominant clan without tags is labeled with the clan name alone (TWDA-19)" do
    result = classify([ [ 1, 2 ], [ 2, 2 ], [ 3, 2 ] ], clans: { 1 => [ "Nosferatu" ], 2 => [ "Nosferatu" ], 3 => [ "Nosferatu" ] },
                                                       disciplines: { 1 => [ "ani" ], 2 => [ "obf" ], 3 => [ "pot" ] })

    assert_equal({ clan: "Nosferatu", tags: [], label: "Nosferatu" }, result)
  end

  # --- TWDA-20 --------------------------------------------------------------

  test "a crypt without any catalogued clan is classified without clan and without tags (TWDA-20)" do
    assert_equal NONE, classify([ [ 1, 6 ], [ 2, 6 ] ], clans: { 1 => [], 2 => [] }, disciplines: { 1 => [ "dom" ], 2 => [ "dom" ] })
  end

  test "an empty crypt or only cards unknown to the maps yields no clan (TWDA-20)" do
    assert_equal NONE, classify([])
    assert_equal NONE, classify([ [ 99, 12 ] ], disciplines: { 99 => [ "dom" ] })
  end

  test "the none label comes from the pt-BR locale (TWDA-20)" do
    assert_equal "Sem clã", I18n.t("twda.archetype.none")
  end

  # --- determinism -----------------------------------------------------------

  test "shuffled input yields the same result (TWDA-19)" do
    lines = [ [ 1, 3 ], [ 2, 3 ], [ 3, 3 ], [ 4, 3 ], [ 5, 2 ] ]
    clans = { 1 => [ "Ventrue" ], 2 => [ "Ventrue" ], 3 => [ "Lasombra" ], 4 => [ "Lasombra" ], 5 => [ "Ventrue", "Lasombra" ] }
    disciplines = { 1 => [ "dom", "for" ], 2 => [ "dom" ], 3 => [ "obt", "dom" ], 4 => [ "dom", "obt" ], 5 => [ "pot" ] }
    expected = classify(lines, clans:, disciplines:)

    assert_equal({ clan: "Lasombra", tags: %w[dom obt], label: "Lasombra (dom obt)" }, expected)
    10.times do |seed|
      shuffled_clans = clans.to_a.shuffle(random: Random.new(seed)).to_h { |id, names| [ id, names.shuffle(random: Random.new(seed)) ] }
      assert_equal expected, classify(lines.shuffle(random: Random.new(seed)), clans: shuffled_clans, disciplines:)
    end
  end
end
