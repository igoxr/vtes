require "test_helper"

class Catalog::Search::CryptFiltersTest < ActiveSupport::TestCase
  ALL_CRYPT = [ "Aabbt Kindred", "Aaradhya, The Callous Tyrant", "Céleste Ancien", "Mzee", "Nameless Wanderer", "Sister Vigil" ].freeze
  NAMED_SECTS = %w[camarilla sabbat laibon independent anarch imbued].freeze

  setup { assert import_catalog_fixture.success? }

  def names(**params)
    Catalog::CardSearch.new(kind: "crypt", **params).results.records.map(&:name)
  end

  test "clan: match, non-match and OR between two clans (CAT-10, CAT-12)" do
    assert_equal [ "Céleste Ancien" ], names(clans: [ "Toreador" ])
    assert_equal [ "Nameless Wanderer" ], names(clans: [ "Hecata" ])
    assert_empty names(clans: [ "Brujah" ])
    assert_equal [ "Aaradhya, The Callous Tyrant", "Céleste Ancien" ], names(clans: [ "Toreador", "Ventrue" ])
  end

  test "discipline: an uppercase code keeps superior only, a lowercase code any level (CAT-10)" do
    assert_equal [ "Aaradhya, The Callous Tyrant" ], names(disciplines: [ "ANI" ])
    assert_equal [ "Aaradhya, The Callous Tyrant", "Céleste Ancien", "Mzee" ], names(disciplines: [ "ani" ])
    assert_empty names(disciplines: [ "obf" ])
    assert_equal [ "Aabbt Kindred", "Céleste Ancien" ], names(disciplines: [ "AUS", "ser" ])
  end

  test "capacity: match, non-match, OR and a non-numeric value" do
    assert_equal [ "Céleste Ancien" ], names(capacities: [ "7" ])
    assert_empty names(capacities: [ "3" ])
    assert_equal [ "Aabbt Kindred", "Céleste Ancien", "Sister Vigil" ], names(capacities: [ "4", "7" ])
    assert_empty names(capacities: [ "abc" ])
  end

  test "group: ANY is matched only by explicit selection" do
    assert_equal [ "Céleste Ancien" ], names(groups: [ "5" ])
    assert_equal [ "Mzee" ], names(groups: [ "ANY" ])
    assert_empty names(groups: [ "1" ])
    assert_equal [ "Céleste Ancien", "Mzee" ], names(groups: [ "5", "ANY" ])
  end

  test "sect: each named sect returns its cards (CAT-28, CAT-29)" do
    assert_equal [ "Céleste Ancien" ], names(sects: [ "camarilla" ])
    assert_equal [ "Aaradhya, The Callous Tyrant" ], names(sects: [ "sabbat" ])
    assert_equal [ "Mzee" ], names(sects: [ "laibon" ])
    assert_equal [ "Aabbt Kindred" ], names(sects: [ "independent" ])
    assert_empty names(sects: [ "anarch" ])
    assert_equal [ "Sister Vigil" ], names(sects: [ "imbued" ])
  end

  test "sect: a card without a sect never appears under a named sect (CAT-20)" do
    NAMED_SECTS.each { |sect| assert_not_includes names(sects: [ sect ]), "Nameless Wanderer", sect }
    assert_not_includes names(sects: NAMED_SECTS), "Nameless Wanderer"
  end

  test "sect: not_required returns the card without a recognized sect and excludes the Imbued card (CAT-29, CAT-31)" do
    assert_equal [ "Nameless Wanderer" ], names(sects: [ "not_required" ])
    assert_equal [ "Céleste Ancien", "Nameless Wanderer" ], names(sects: [ "not_required", "camarilla" ])
  end

  test "sect: any, alone or with another sect, is the same as no sect filter (CAT-28)" do
    assert_equal ALL_CRYPT, names
    assert_equal ALL_CRYPT, names(sects: [ "any" ])
    assert_equal ALL_CRYPT, names(sects: [ "any", "sabbat" ])
  end

  test "title: match and non-match" do
    assert_equal [ "Céleste Ancien" ], names(titles: [ "prince" ])
    assert_equal [ "Aaradhya, The Callous Tyrant", "Mzee" ], names(titles: [ "cardinal", "magaji" ])
    assert_empty names(titles: [ "baron" ])
  end

  test "trait: structured traits only, never a trait from the text (CAT-26)" do
    assert_equal [ "Céleste Ancien" ], names(traits: [ "advanced" ])
    assert_equal [ "Nameless Wanderer" ], names(traits: [ "banned" ])
    assert_empty names(traits: [ "non-unique" ])
    assert_equal %w[advanced banned],
                 CardAttribute.joins(:card).where(category: "trait", cards: { kind: "crypt" }).distinct.order(:value).pluck(:value)
  end

  test "categories combine with AND, including the term (CAT-11)" do
    assert_equal [ "Céleste Ancien" ], names(clans: [ "Toreador" ], disciplines: [ "ani" ], q: "celeste")
    assert_empty names(clans: [ "Ventrue" ], disciplines: [ "ani" ], q: "celeste")
    assert_empty names(clans: [ "Toreador" ], disciplines: [ "ANI" ])
    assert_equal [ "Aaradhya, The Callous Tyrant" ], names(disciplines: [ "ani" ], sects: [ "sabbat" ], titles: [ "cardinal" ])
  end

  test "an unknown value matches nothing without raising" do
    assert_empty names(clans: [ "Nope" ])
    assert_empty names(disciplines: [ "Ani" ])
    assert_empty names(sects: [ "nope" ])
    assert_empty names(titles: [ "nope" ])
  end

  test "criteria keep the normalized crypt filters" do
    criteria = Catalog::CardSearch.new(clans: [ " Toreador ", "", "Toreador" ], sects: "any", types: [ "Combat" ]).criteria

    assert_equal [ "Toreador" ], criteria["clans"]
    assert_equal [ "any" ], criteria["sects"]
    assert_not criteria.key?("types")
    assert_not criteria.key?("titles")
  end
end
