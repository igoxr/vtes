require "test_helper"

class Catalog::FilterOptionsTest < ActiveSupport::TestCase
  # CAT-27, in order.
  EXPANSIONS = %w[
    ANY BCP PROMO POD 5TH26 NB26 5TH25-SAB NB25 5TH25-HEC 5TH24-LAS 30TH 5TH24-CMP NB23 EOG SOB FOL NB22 5TH21 UNL
    5TH20 FB 25TH SP19 ANT19 HTB18 KOT18 LK ANT17 AU TU DM HTB10 EK KOT08 TR BSC LOTN SOC 3RD NOR LOB KMW 10TH GEH BH
    ANA CE BL FN SW SAB AH DS VTES JYH
  ].freeze
  # CAT-28, in order.
  SECTS = %w[any not_required camarilla sabbat laibon independent anarch imbued].freeze

  setup { assert import_catalog_fixture.success? }

  test "crypt lists only crypt clans, disciplines, groups and capacities" do
    options = Catalog::FilterOptions.for("crypt")

    assert_equal [ "Akunanse", "Avenger", "Follower of Set", "Hecata", "Toreador", "Ventrue" ], options.clans
    assert_equal %w[abo ani aus cel def dom for jud pot pre ser], options.disciplines.map(&:last).sort
    assert_includes options.disciplines, [ "Animalism", "ani" ]
    assert_equal [ "2", "3", "4", "5", "6", "ANY" ], options.groups
    assert_equal [ 2, 4, 5, 7, 10 ], options.capacities
    assert_equal [ "cardinal", "magaji", "prince" ], options.titles
    assert_empty options.types
    assert_empty options.pool_costs
  end

  test "superior levels are listed only for disciplines some crypt card has at superior (LRF-07)" do
    assert_equal %w[ani aus dom for pot pre], Catalog::FilterOptions.for("crypt").superior_disciplines
    assert_empty Catalog::FilterOptions.for("library").superior_disciplines
  end

  test "library lists types, costs and its own clans and disciplines" do
    options = Catalog::FilterOptions.for("library")

    assert_equal [ "Action", "Action Modifier", "Combat", "Equipment", "Political Action", "Power", "Reaction" ], options.types
    assert_equal [ "2", "X" ], options.pool_costs
    assert_equal [ "1", "X" ], options.blood_costs
    assert_equal [ "1" ], options.conviction_costs
    assert_equal [ "Tremere", "Tremere antitribu" ], options.clans
    assert_equal %w[ani pot pre spi], options.disciplines.map(&:last).sort
    assert_equal [ "inner circle", "justicar", "titled" ], options.titles
    assert_empty options.groups
    assert_empty options.capacities
  end

  test "traits come only from the structured card attributes (CAT-26)" do
    assert_equal [ "advanced", "banned" ], Catalog::FilterOptions.for("crypt").traits
    assert_equal [ "banned", "burn_option", "non-anarch" ], Catalog::FilterOptions.for("library").traits
  end

  test "precons are SET code pairs that exclude C U R V and empty codes (CAT-25)" do
    crypt = Catalog::FilterOptions.for("crypt").precons
    library = Catalog::FilterOptions.for("library").precons
    ce = CardSet.find_by!(abbrev: "CE")

    assert_equal [ "HttB PSal", "KoT B", "POD DTC", "SP PoS", "SV5 PPower", "V5 PL", "V5 PX", "V5A PB", "V5C PR" ], crypt.map(&:first)
    assert_includes library, [ "CE PTo", "#{ce.id}:PTo" ]
    assert_empty (crypt + library).map(&:first).grep(/ (C|U|R|V)?\z/)
  end

  test "artists are card-level name and id pairs of the kind" do
    assert_equal [ "Artist One", "Greg Simanson", "Né Né Thomas" ], Catalog::FilterOptions.for("library").artists.map(&:first)
    assert_includes Catalog::FilterOptions.for("crypt").artists, [ "Ken Meyer, Jr.", Artist.find_by!(name: "Ken Meyer, Jr.").id ]
  end

  test "expansions are the 55 CAT-27 keys in order for both kinds, never a raw Abbrev (CAT-27, CAT-32)" do
    %w[crypt library].each do |kind|
      expansions = Catalog::FilterOptions.for(kind).expansions

      assert_equal EXPANSIONS, expansions, kind
      assert_equal 55, expansions.size
      assert_includes expansions, "NB26"
      assert_not_includes expansions, "V5"
    end
  end

  test "sects are the 8 CAT-28 values in order for both kinds (CAT-28)" do
    assert_equal SECTS, Catalog::FilterOptions.for("crypt").sects
    assert_equal SECTS, Catalog::FilterOptions.for("library").sects
  end
end
