require "test_helper"

class Catalog::Search::LibraryFiltersTest < ActiveSupport::TestCase
  # Library cards the base fixture lacks: an `Action/Combat` type with
  # `Potence/Fortitude`, and anarch, non-camarilla-only and non-sterile requirements.
  EXTRA_LIBRARY = <<~CSV.freeze
    "100007","Brute Force","","Action/Combat","","","Potence/Fortitude","1","","","","Strike: 3R.","","Jyhad:C","","",""
    "100008","Anarch Revolt","","Master","","","","","","","","Each Methuselah burns 1 pool.","","Jyhad:C","","",""
    "100009","Loyal Opposition","","Political Action","","","","","","","","Requires a non-Camarilla vampire.","","Jyhad:C","","",""
  CSV
  EXTRA_META = <<~CSV.freeze
    "100007","Brute Force","non-sterile"
    "100008","Anarch Revolt","anarch"
    "100009","Loyal Opposition","non-camarilla"
  CSV
  ALL_LIBRARY = [
    ".44 Magnum", "Abbot", "Anarch Revolt", "Brute Force", "Independent Gambit", "Loyal Opposition",
    "Path Devotion", "Spirit Ward", "Unaligned Vote"
  ].freeze

  setup do
    entries = catalog_fixture_entries
    result = import_catalog_fixture("vteslib.csv" => entries["vteslib.csv"] + EXTRA_LIBRARY,
                                    "vteslibmeta.csv" => entries["vteslibmeta.csv"] + EXTRA_META)
    assert result.success?, result.errors.inspect
  end

  def names(**params)
    Catalog::CardSearch.new(kind: "library", **params).results.records.map(&:name)
  end

  test "type: each part of a combined type matches, with OR between types (CAT-10, CAT-12)" do
    assert_equal [ "Brute Force", "Independent Gambit" ], names(types: [ "Action" ])
    assert_equal [ "Brute Force", "Spirit Ward" ], names(types: [ "Combat" ])
    assert_equal [ "Abbot" ], names(types: [ "Reaction" ])
    assert_empty names(types: [ "Event" ])
    assert_equal [ ".44 Magnum", "Path Devotion" ], names(types: [ "Equipment", "Power" ])
  end

  test "discipline: any requirement group containing it matches (& and /)" do
    assert_equal [ "Abbot", "Brute Force" ], names(disciplines: [ "pot" ])
    assert_equal [ "Abbot" ], names(disciplines: [ "pre" ])
    assert_equal [ "Brute Force" ], names(disciplines: [ "for" ])
    assert_equal [ "Spirit Ward" ], names(disciplines: [ "ani" ])
    assert_empty names(disciplines: [ "obf" ])
    assert_equal [ "Brute Force", "Spirit Ward" ], names(disciplines: [ "for", "spi" ])
  end

  test "clan: either clan of a Tremere/Tremere antitribu card matches" do
    assert_equal [ "Spirit Ward" ], names(clans: [ "Tremere" ])
    assert_equal [ "Spirit Ward" ], names(clans: [ "Tremere antitribu" ])
    assert_empty names(clans: [ "Brujah" ])
  end

  test "costs: X is filterable and a card without the cost never matches (CAT-20)" do
    assert_equal [ "Independent Gambit" ], names(pool_costs: [ "X" ])
    assert_equal [ ".44 Magnum", "Brute Force", "Independent Gambit" ], names(pool_costs: [ "1", "2", "X" ])
    assert_empty names(pool_costs: [ "0" ])
    assert_equal [ "Spirit Ward" ], names(blood_costs: [ "X" ])
    assert_equal [ "Abbot", "Spirit Ward" ], names(blood_costs: [ "1", "X" ])
    assert_equal [ "Path Devotion" ], names(conviction_costs: [ "1" ])
    assert_empty names(conviction_costs: [ "2" ])
  end

  test "sect: requirement sects, including imbued (CAT-28)" do
    assert_equal [ "Abbot" ], names(sects: [ "sabbat" ])
    assert_equal [ "Anarch Revolt" ], names(sects: [ "anarch" ])
    assert_equal [ "Independent Gambit" ], names(sects: [ "independent" ])
    assert_equal [ "Path Devotion" ], names(sects: [ "imbued" ])
    assert_empty names(sects: [ "camarilla" ])
  end

  test "sect: not_required returns cards with no sect requirement, a non-camarilla-only card included (CAT-31)" do
    expected = [ ".44 Magnum", "Brute Force", "Loyal Opposition", "Spirit Ward", "Unaligned Vote" ]

    assert_equal expected, names(sects: [ "not_required" ])
    assert_equal [ "Abbot", *expected ].sort, names(sects: [ "not_required", "sabbat" ]).sort
  end

  test "sect: any, alone or with another sect, is the same as no sect filter (CAT-28)" do
    assert_equal ALL_LIBRARY, names
    assert_equal ALL_LIBRARY, names(sects: [ "any" ])
    assert_equal ALL_LIBRARY, names(sects: [ "any", "anarch" ])
  end

  test "title: requirement titles" do
    assert_equal [ "Spirit Ward" ], names(titles: [ "justicar" ])
    assert_equal [ "Spirit Ward", "Unaligned Vote" ], names(titles: [ "inner circle", "titled" ])
    assert_empty names(titles: [ "prince" ])
  end

  test "trait: burn option, banned and vteslibmeta traits (CAT-26)" do
    assert_equal [ "Abbot", "Spirit Ward" ], names(traits: [ "burn_option" ])
    assert_equal [ "Brute Force" ], names(traits: [ "non-sterile" ])
    assert_equal [ "Loyal Opposition" ], names(traits: [ "non-camarilla" ])
    assert_equal [ "Unaligned Vote" ], names(traits: [ "banned" ])
    assert_empty names(traits: [ "weapon" ])
  end

  test "categories combine with AND, including the term (CAT-11)" do
    assert_equal [ "Brute Force" ], names(types: [ "Combat" ], disciplines: [ "pot" ])
    assert_equal [ "Spirit Ward" ], names(types: [ "Combat" ], clans: [ "Tremere" ], q: "ward")
    assert_empty names(types: [ "Combat" ], disciplines: [ "pot" ], q: "ward")
    assert_empty names(types: [ "Combat" ], sects: [ "sabbat" ])
  end

  test "criteria keep the normalized library filters" do
    criteria = Catalog::CardSearch.new(kind: "library", pool_costs: [ "X", " X " ], capacities: [ "4" ]).criteria

    assert_equal [ "X" ], criteria["pool_costs"]
    assert_not criteria.key?("capacities")
  end
end
