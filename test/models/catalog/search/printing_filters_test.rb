require "test_helper"

class Catalog::Search::PrintingFiltersTest < ActiveSupport::TestCase
  # SoB and EoG share a release date.
  EXTRA_SETS = <<~CSV.freeze
    "300037","SoB","20230512","Shadows of Berlin","Black Chantry Productions"
    "300038","EoG","20230512","Echoes of Gehenna","Black Chantry Productions"
  CSV
  # Library cards printed in a single source each, so every negative case
  # has a same-kind card without incidental printings.
  EXTRA_LIBRARY = [
    [ 100010, "Jyhad Relic", "Jyhad:C" ],
    [ 100011, "Print Only", "POD:DTC" ],
    [ 100012, "Berlin Ally", "SoB:C" ],
    [ 100013, "Gehenna Echo", "EoG:C" ],
    [ 100014, "Twin Release", "SoB:C, EoG:C" ],
    [ 100015, "Unmapped Relic", "XYZ:C" ],
    [ 100016, "Lasombra Lure", "V5:PL1" ],
    [ 100017, "Sabbat Pre", "SP:PoS1" ],
    [ 100018, "Sabbat Path", "SV5:PPower1" ],
    [ 100019, "Camarilla Common", "CE:C" ],
    [ 100020, "Tremere Trick", "V5:PTr1" ],
    [ 100021, "New York Night", "V5:SoNY1" ]
  ].map { |id, name, set| %("#{id}","#{name}","","Master","","","","","","","","Text.","","#{set}","","","") }.join("\n") + "\n"

  setup do
    entries = catalog_fixture_entries
    result = import_catalog_fixture("vtessets.csv" => entries["vtessets.csv"] + EXTRA_SETS,
                                    "vteslib.csv" => entries["vteslib.csv"] + EXTRA_LIBRARY)
    assert result.success?, result.errors.inspect
  end

  def names(kind: "library", **params)
    Catalog::CardSearch.new(kind:, **params).results.records.map(&:name)
  end

  test "any: a printing in the option, with OR between options and AND with the term (CAT-11, CAT-12, CAT-25)" do
    assert_equal [ ".44 Magnum", "Camarilla Common" ], names(expansions: [ "CE" ])
    assert_not_includes names(expansions: [ "CE" ]), "Jyhad Relic"
    assert_equal [ ".44 Magnum", "Camarilla Common", "Sabbat Pre" ], names(expansions: [ "CE", "SP19" ], set_mode: "any")
    assert_equal [ ".44 Magnum" ], names(expansions: [ "CE" ], q: "magnum")
    assert_empty names(expansions: [ "CE" ], q: "relic")
  end

  test "only: printed in the selected sets and nowhere else" do
    assert_equal [ "Camarilla Common" ], names(expansions: [ "CE" ], set_mode: "only")
    assert_equal [ "Berlin Ally", "Gehenna Echo", "Twin Release" ], names(expansions: [ "SOB", "EOG" ], set_mode: "only")
    assert_equal [ "Berlin Ally" ], names(expansions: [ "SOB" ], set_mode: "only")
    assert_equal [ "Print Only" ], names(expansions: [ "POD" ], set_mode: "only")
  end

  test "newer: a printing dated on or after the option; V5 segment keys compare as 2020 (R14)" do
    assert_equal [ "Path Devotion", "Sabbat Path", "Spirit Ward", "Unaligned Vote", "Unmapped Relic" ],
                 names(expansions: [ "5TH24-CMP" ], set_mode: "newer")
    assert_includes names(expansions: [ "5TH24-LAS" ], set_mode: "newer"), "Sabbat Path"
    assert_not_includes names(expansions: [ "5TH24-LAS" ], set_mode: "newer"), "Jyhad Relic"
  end

  test "older: a printing dated on or before the option; a V5:PL-only card counts as 2020 (R14)" do
    older = names(expansions: [ "5TH21" ], set_mode: "older")

    assert_includes older, "Lasombra Lure"
    assert_includes older, "Jyhad Relic"
    assert_not_includes older, "Sabbat Path"
    assert_not_includes older, "Berlin Ally"
    assert_not_includes older, "Print Only"
  end

  test "newer and older include the selected set itself and a same-date set (Q25=A)" do
    newer = names(expansions: [ "SOB" ], set_mode: "newer")
    assert_includes newer, "Berlin Ally"
    assert_includes newer, "Gehenna Echo"
    assert_includes newer, "Twin Release"
    assert_not_includes newer, "Jyhad Relic"

    older = names(expansions: [ "EOG" ], set_mode: "older")
    assert_includes older, "Gehenna Echo"
    assert_includes older, "Berlin Ally"
    assert_includes older, "Twin Release"
    assert_not_includes older, "Sabbat Path"
  end

  test "not_newer: a dated printing and none after the option; a same-date set is not newer" do
    assert_equal [ ".44 Magnum", "Camarilla Common", "Independent Gambit", "Jyhad Relic", "Lasombra Lure",
                   "New York Night", "Sabbat Pre", "Tremere Trick" ],
                 names(expansions: [ "NB22" ], set_mode: "not_newer")
    tie = names(expansions: [ "SOB" ], set_mode: "not_newer")
    assert_includes tie, "Gehenna Echo"
    assert_includes tie, "Twin Release"
    assert_not_includes tie, "Abbot"
  end

  test "not_older: a dated printing and none before the option; a same-date set is not older" do
    not_older = names(expansions: [ "NB22" ], set_mode: "not_older")

    assert_equal [ "Berlin Ally", "Gehenna Echo", "Sabbat Path", "Twin Release", "Unmapped Relic" ], not_older
    assert_includes names(expansions: [ "EOG" ], set_mode: "not_older"), "Berlin Ally"
    assert_not_includes names(expansions: [ "EOG" ], set_mode: "not_older"), "Jyhad Relic"
  end

  test "first and reprint per option, with a same-date set neither earlier nor later" do
    assert_equal [ "Camarilla Common" ], names(expansions: [ "CE" ], print_status: "first")
    assert_equal [ ".44 Magnum" ], names(expansions: [ "CE" ], print_status: "reprint")
    assert_equal [ "Camarilla Common", "Sabbat Pre" ], names(expansions: [ "CE", "SP19" ], print_status: "first")
    assert_equal [ "Gehenna Echo", "Twin Release" ], names(expansions: [ "EOG" ], print_status: "first")
    assert_empty names(expansions: [ "EOG" ], print_status: "reprint")
  end

  test "KOT08 and KOT18 give identical results in first and reprint (R12, R14)" do
    assert_equal [ "Aabbt Kindred" ], names(kind: "crypt", expansions: [ "KOT08" ], print_status: "first")
    assert_equal [ "Aabbt Kindred" ], names(kind: "crypt", expansions: [ "KOT18" ], print_status: "first")
    assert_empty names(kind: "crypt", expansions: [ "KOT08" ], print_status: "reprint")
    assert_empty names(kind: "crypt", expansions: [ "KOT18" ], print_status: "reprint")
  end

  test "POD returns nothing in the date modes" do
    %w[newer older not_newer not_older].each do |mode|
      assert_empty names(expansions: [ "POD" ], set_mode: mode), mode
    end
    assert_empty names(expansions: [ "POD" ], print_status: "first")
    assert_empty names(expansions: [ "POD" ], print_status: "reprint")
  end

  test "print status and set mode without a specific option are ignored" do
    all = names

    assert_equal 18, all.size
    assert_equal all, names(print_status: "first")
    assert_equal all, names(set_mode: "only", print_status: "reprint")
    assert_equal all, names(expansions: [ "ANY" ], print_status: "first", set_mode: "newer")
  end

  test "ANY equals no filter and includes the unmapped-set card, which no specific key returns (CAT-30, Q17=A)" do
    assert_equal names, names(expansions: [ "ANY" ])
    assert_includes names(expansions: [ "ANY" ]), "Unmapped Relic"
    (Catalog::Expansions::OPTIONS - [ "ANY" ]).each do |key|
      assert_not_includes names(expansions: [ key ]), "Unmapped Relic", key
    end
  end

  test "BCP returns V5 and Promo cards, not a Jyhad-only or POD-only card (D5/Q19=A)" do
    bcp = names(expansions: [ "BCP" ])

    assert_includes bcp, "Lasombra Lure"
    assert_includes bcp, "Unaligned Vote"
    assert_includes bcp, "Spirit Ward"
    assert_not_includes bcp, "Jyhad Relic"
    assert_not_includes bcp, "Print Only"
  end

  # Re-imports the fixture plus one more library card printed as `set`.
  def import_with_card(name, set)
    entries = catalog_fixture_entries
    row = %("100022","#{name}","","Master","","","","","","","","Text.","","#{set}","","","")
    result = import_catalog_fixture("vtessets.csv" => entries["vtessets.csv"] + EXTRA_SETS,
                                    "vteslib.csv" => entries["vteslib.csv"] + EXTRA_LIBRARY + row + "\n")
    assert result.success?, result.errors.inspect
  end

  test "BCP includes a card printed only as an old promo (D5/Q19=A)" do
    import_with_card("Old Promo", "Promo-20080203")

    assert_includes names(expansions: [ "BCP" ]), "Old Promo"
    assert_includes names(expansions: [ "PROMO" ]), "Old Promo"
  end

  test "only works per printing: a V5 printing matching a selected segment key is inside the selection" do
    import_with_card("Mixed Fifth", "V5:PL1/PTr1")

    assert_equal [ "Lasombra Lure", "Mixed Fifth" ], names(expansions: [ "5TH24-LAS" ], set_mode: "only")
  end

  test "group keys PROMO and POD (CAT-30)" do
    assert_equal [ ".44 Magnum", "Spirit Ward", "Unaligned Vote" ], names(expansions: [ "PROMO" ])
    assert_equal [ "Print Only" ], names(expansions: [ "POD" ])
    assert_equal [ "Aabbt Kindred" ], names(kind: "crypt", expansions: [ "POD" ])
  end

  test "aliased keys resolve to their source sets and V5 segments (CAT-30, CAT-33)" do
    assert_equal [ "Aabbt Kindred" ], names(kind: "crypt", expansions: [ "KOT08" ])
    assert_equal [ "Aabbt Kindred" ], names(kind: "crypt", expansions: [ "KOT18" ])
    assert_equal [ "Lasombra Lure" ], names(expansions: [ "5TH24-LAS" ])
    assert_equal [ "New York Night", "Path Devotion", "Unaligned Vote" ], names(expansions: [ "5TH26" ])
    assert_equal [ "Sabbat Pre" ], names(expansions: [ "SP19" ])
    assert_equal [ "Sabbat Path" ], names(expansions: [ "5TH25-SAB" ])
  end

  test "a sourceless or unknown key returns nothing without raising" do
    assert_empty names(expansions: [ "NB26" ])
    assert_empty names(expansions: [ "NOPE" ])
  end

  def precon(abbrev, code) = "#{CardSet.find_by!(abbrev:).id}:#{code}"
  def artist(name) = Artist.find_by!(name:).id.to_s

  test "precon: a segment code of that set, never a rarity code (CAT-25)" do
    assert_equal [ ".44 Magnum" ], names(precons: [ precon("CE", "PTo") ])
    assert_not_includes names(precons: [ precon("CE", "PTo") ]), "Camarilla Common"
    assert_empty names(precons: [ precon("CE", "C") ])
    assert_equal [ ".44 Magnum", "Abbot" ], names(precons: [ precon("CE", "PTo"), precon("HttB", "PSal") ])
  end

  test "precon: a malformed value matches nothing without raising" do
    assert_empty names(precons: [ "x:y" ])
    assert_empty names(precons: [ "CE:PTo" ])
    assert_empty names(precons: [ "99999999999999999999:PTo" ])
  end

  test "artist: a two-artist card is found by either one; artist and set combine with AND (CAT-12, CAT-25)" do
    assert_equal [ ".44 Magnum" ], names(artists: [ artist("Né Né Thomas") ])
    assert_equal [ ".44 Magnum" ], names(artists: [ artist("Greg Simanson") ])
    assert_equal [ ".44 Magnum", "Abbot" ], names(artists: [ artist("Greg Simanson"), artist("Artist One") ])
    assert_equal [ "Abbot" ], names(artists: [ artist("Artist One") ], expansions: [ "HTB10" ])
    assert_empty names(artists: [ artist("Artist One") ], expansions: [ "CE" ])
    assert_empty names(artists: [ "abc" ])
  end

  test "criteria keep valid set mode and print status only" do
    criteria = Catalog::CardSearch.new(expansions: [ "CE" ], set_mode: "sideways", print_status: "first").criteria

    assert_equal [ "CE" ], criteria["expansions"]
    assert_not criteria.key?("set_mode")
    assert_equal "first", criteria["print_status"]
  end
end
