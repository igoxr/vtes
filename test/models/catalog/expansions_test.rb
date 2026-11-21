require "test_helper"

class Catalog::ExpansionsTest < ActiveSupport::TestCase
  SourceSet = Struct.new(:id, :abbrev, :full_name, :release_date, keyword_init: true)

  # CAT-27, in order.
  CAT27_KEYS = %w[
    ANY BCP PROMO POD 5TH26 NB26 5TH25-SAB NB25 5TH25-HEC 5TH24-LAS 30TH 5TH24-CMP NB23 EOG SOB FOL NB22
    5TH21 UNL 5TH20 FB 25TH SP19 ANT19 HTB18 KOT18 LK ANT17 AU TU DM HTB10 EK KOT08 TR BSC LOTN SOC 3RD
    NOR LOB KMW 10TH GEH BH ANA CE BL FN SW SAB AH DS VTES JYH
  ].freeze

  # The 45 product rows of the real vtessets.csv: Abbrev, Full Name, Release Date, expected keys.
  PRODUCT_SETS = [
    [ "Jyhad", "Jyhad", "19940816", %w[JYH] ],
    [ "VTES", "Vampire: The Eternal Struggle", "19950915", %w[VTES] ],
    [ "DS", "Dark Sovereigns", "19951215", %w[DS] ],
    [ "AH", "Ancient Hearts", "19960529", %w[AH] ],
    [ "Sabbat", "Sabbat", "19961028", %w[SAB] ],
    [ "SW", "Sabbat War", "20001031", %w[SW] ],
    [ "FN", "Final Nights", "20010611", %w[FN] ],
    [ "BL", "Bloodlines", "20011203", %w[BL] ],
    [ "CE", "Camarilla Edition", "20020819", %w[CE] ],
    [ "Anarchs", "Anarchs", "20030519", %w[ANA] ],
    [ "BH", "Black Hand", "20031117", %w[BH] ],
    [ "Gehenna", "Gehenna", "20040517", %w[GEH] ],
    [ "Tenth", "Tenth Anniversary", "20041213", %w[10TH] ],
    [ "KMW", "Kindred Most Wanted", "20050221", %w[KMW] ],
    [ "LoB", "Legacies of Blood", "20051114", %w[LOB] ],
    [ "NoR", "Nights of Reckoning", "20060410", %w[NOR] ],
    [ "Third", "Third Edition", "20060904", %w[3RD] ],
    [ "SoC", "Sword of Caine", "20070319", %w[SOC] ],
    [ "LotN", "Lords of the Night", "20070926", %w[LOTN] ],
    [ "BSC", "Blood Shadowed Court", "20080414", %w[BSC] ],
    [ "TR", "Twilight Rebellion", "20080528", %w[TR] ],
    [ "KoT", "Keepers of Tradition", "20081119", %w[KOT08 KOT18] ],
    [ "EK", "Ebony Kingdom", "20090527", %w[EK] ],
    [ "HttB", "Heirs to the Blood", "20100203", %w[HTB10 HTB18] ],
    [ "DM", "Danse Macabre", "20131005", %w[DM] ],
    [ "TU", "The Unaligned", "20141004", %w[TU] ],
    [ "AU", "Anarch Unbound", "20160117", %w[AU] ],
    [ "Anthology", "Anthology", "20170511", %w[ANT17] ],
    [ "LK", "Lost Kindred", "20180609", %w[LK] ],
    [ "SP", "Sabbat Preconstructed", "20190216", %w[SP19] ],
    [ "25th", "Twenty-Fifth Anniversary", "20190816", %w[25TH] ],
    [ "FB", "First Blood", "20191001", %w[FB] ],
    [ "V5", "Fifth Edition", "20201130", %w[5TH26 5TH25-HEC 5TH24-LAS 5TH20] ],
    [ "V5A", "Fifth Edition (Anarch)", "20211201", %w[5TH21] ],
    [ "NB", "New Blood", "20220417", %w[NB22] ],
    [ "FoL", "Fall of London", "20221014", %w[FOL] ],
    [ "SoB", "Shadows of Berlin", "20230630", %w[SOB] ],
    [ "EoG", "Echoes of Gehenna", "20230630", %w[EOG] ],
    [ "NB2", "New Blood II", "20230801", %w[NB23] ],
    [ "V5C", "Fifth Edition (Companion)", "20240101", %w[5TH24-CMP] ],
    [ "30th", "Thirtieth Anniversary", "20240720", %w[30TH] ],
    [ "NB3", "New Blood III", "20250531", %w[NB25] ],
    [ "SV5", "Sabbat V5", "20251026", %w[5TH25-SAB] ],
    [ "SoNY", "Secrets of New York", "20261101", %w[5TH26] ],
    [ "NBr", "Noites Brasileiras", "20261101", %w[5TH26] ]
  ].freeze

  # The 75 Promo-YYYYMMDD rows of the real vtessets.csv.
  PROMO_DATES = %w[
    19960101 20010302 20010428 20011201 20020201 20020704 20020811 20021101 20021201 20030307 20030901 20031105
    20040301 20040409 20040411 20041015 20050115 20050122 20050611 20050914 20051001 20051026 20060123 20060213
    20060417 20060710 20060902 20061026 20061101 20061126 20070101 20070601 20080203 20080810 20081023 20081119
    20090401 20090929 20100510 20150211 20150212 20150213 20150214 20150215 20150216 20150217 20150218 20150219
    20150220 20150221 20181004 20190408 20190601 20190614 20190615 20190629 20190816 20190818 20191005 20191027
    20191123 20200511 20201030 20201123 20210310 20210331 20210701 20210709 20211015 20211113 20220730 20221022
    20230531 20251129 20250620
  ].freeze

  def keys(abbrev, full_name = nil, date = nil, segment: nil)
    Catalog::Expansions.keys_for(abbrev:, full_name:, release_date: date && Date.parse(date), segment:)
  end

  def v5(segment) = keys("V5", "Fifth Edition", "20201130", segment:)

  # CAT-27, CAT-32
  test "OPTIONS is the CAT-27 key list in order" do
    assert_equal 55, CAT27_KEYS.size
    assert_equal CAT27_KEYS, Catalog::Expansions::OPTIONS
  end

  test "every key the alias table can produce is a CAT-27 key (none built from Abbrev + year)" do
    produced = Catalog::Expansions::ALIASES.flat_map(&:keys)
    assert_empty produced - CAT27_KEYS

    resolved = PRODUCT_SETS.flat_map { |abbrev, name, date, _| keys(abbrev, name, date) }
    assert_empty resolved - CAT27_KEYS
    assert_not_includes resolved, "V520"
    assert_not_includes resolved, "NB2022"
  end

  # CAT-30: one case per row of the real vtessets.csv
  test "the 45 real product sets resolve to their keys" do
    assert_equal 45, PRODUCT_SETS.size
    PRODUCT_SETS.each do |abbrev, name, date, expected|
      assert_equal expected.sort, keys(abbrev, name, date).sort, abbrev
    end
  end

  test "the 75 real Promo-YYYYMMDD sets resolve to PROMO" do
    assert_equal 75, PROMO_DATES.size
    PROMO_DATES.each do |date|
      assert_equal %w[PROMO], keys("Promo-#{date}", "#{date[0, 4]} promo", date), date
    end
  end

  test "derived abbreviations: POD and every Promo token" do
    assert_equal %w[POD], keys("POD")
    assert_equal %w[PROMO], keys("Promo")
    assert_equal %w[PROMO], keys("PROMO")
    assert_equal %w[PROMO], keys("Promo-20080203", "2008 Tournament promo", "20080203")
    assert_equal %w[PROMO], keys("Promo-20221101")
  end

  test "renamed and shared sets" do
    assert_equal %w[KOT08 KOT18], keys("KoT", "Keepers of Tradition", "20081119")
    assert_equal %w[HTB10 HTB18], keys("HttB", "Heirs to the Blood", "20100203")
    assert_equal %w[ANT17], keys("BAnt")
    assert_equal %w[ANT17], keys("BAnt", "Berlin Anthology", "20170101")
    assert_equal %w[ANT17], keys("Anthology", "Anthology", "20170511")
    assert_equal %w[5TH21], keys("V5A", "Fifth Edition (Anarch)", "20211201")
    assert_equal %w[5TH24-CMP], keys("V5C", "Fifth Edition (Companion)", "20240101")
    assert_equal %w[NB22], keys("NB", "New Blood", "20220417")
    assert_equal %w[NB23], keys("NB2", "New Blood II", "20230801")
    assert_equal %w[NB25], keys("NB3", "New Blood III", "20250531")
    assert_equal %w[3RD], keys("Third", "Third Edition", "20060904")
    assert_equal %w[LOTN], keys("LotN", "Lords of the Night", "20070926")
    assert_equal %w[JYH], keys("Jyhad", "Jyhad", "19940816")
  end

  # CAT-30, D4/Q18
  test "V5 segments resolve per the Q18 split" do
    %w[PM PN PTo PTr PV].each { |segment| assert_equal %w[5TH20], v5(segment), segment }
    assert_equal %w[5TH24-LAS], v5("PL")
    assert_equal %w[5TH25-HEC], v5("PH")
    assert_equal %w[5TH26], v5("NBr")
    assert_equal %w[5TH26], v5("SoNY")
  end

  test "an unlisted V5 segment resolves to 5TH20 and is listed" do
    assert_equal %w[5TH20], v5("PX")
    assert_equal %w[PX], Catalog::Expansions.unlisted_v5_segments(%w[PM PX PL PH SoNY NBr PTr])
  end

  test "V5A and V5C are whole sets" do
    %w[PB PBh PG PMin].each do |segment|
      assert_equal %w[5TH21], keys("V5A", "Fifth Edition (Anarch)", "20211201", segment:)
    end
    %w[PR PSal PTz].each do |segment|
      assert_equal %w[5TH24-CMP], keys("V5C", "Fifth Edition (Companion)", "20240101", segment:)
    end
  end

  test "SV5 is 5TH25-SAB and the 2019 SP is SP19, never 5TH25-SAB" do
    assert_equal %w[5TH25-SAB], keys("SV5", "Sabbat V5", "20251026", segment: "PPower")
    assert_equal %w[SP19], keys("SP", "Sabbat Preconstructed", "20190216", segment: "PoS")
  end

  test "a homonymous NB from 2026 does not resolve to NB22" do
    assert_equal [], keys("NB", "New Blood", "20260601")
    assert_equal [], keys("NB", "New Blood III (Companion)", "20261201")
  end

  # CAT-33
  test "SV5 and Sabbat Paths 2025 are the same entity" do
    assert_equal %w[5TH25-SAB], keys("SV5", "Sabbat V5", "20251026")
    assert_equal %w[5TH25-SAB], keys("SP", "Sabbat Paths", "20250901")
    assert_equal %w[5TH25-SAB], keys("5th", "Fifth Edition (Sabbat)", "20251026")
  end

  test "SoNY and NBr sets are 5TH26, and the base name resolves without the '26 suffix" do
    assert_equal %w[5TH26], keys("SoNY", "Secrets of New York", "20261101")
    assert_equal %w[5TH26], keys("NBr", "Noites Brasileiras", "20261101")
    assert_equal %w[5TH26], keys("5th", "Fifth Edition (SoNY & NBr)", "20261101")
  end

  # Q17=A, D5/Q19=A, R11
  test "unknown Abbrev has no key and is listed by unmapped" do
    xyz = SourceSet.new(id: 1, abbrev: "XYZ", full_name: "Unlisted Test Set", release_date: Date.new(2026, 3, 1))
    pod = SourceSet.new(id: 2, abbrev: "POD")

    assert_equal [], keys("XYZ", "Unlisted Test Set", "20260301")
    assert_equal %w[XYZ], Catalog::Expansions.unmapped([ xyz, pod ])
  end

  test "ANY means no filter" do
    assert_nil Catalog::Expansions.conditions_for(%w[ANY], [])
    assert_nil Catalog::Expansions.conditions_for(%w[ANY KOT08], [ SourceSet.new(id: 1, abbrev: "POD") ])
  end

  test "BCP expands to BCP_KEYS, including PROMO and excluding POD" do
    expected = CAT27_KEYS[CAT27_KEYS.index("5TH26")..CAT27_KEYS.index("ANT17")] + %w[PROMO]
    assert_equal expected.sort, Catalog::Expansions::BCP_KEYS.sort
    assert_not_includes Catalog::Expansions::BCP_KEYS, "POD"

    promo = SourceSet.new(id: 1, abbrev: "Promo-20080203", full_name: "2008 Tournament promo", release_date: Date.new(2008, 2, 3))
    pod = SourceSet.new(id: 2, abbrev: "POD")
    jyhad = SourceSet.new(id: 3, abbrev: "Jyhad", full_name: "Jyhad", release_date: Date.new(1994, 8, 16))
    lk = SourceSet.new(id: 4, abbrev: "LK", full_name: "Lost Kindred", release_date: Date.new(2018, 6, 9))

    assert_equal [ [ 1, nil, nil ], [ 4, nil, nil ] ], Catalog::Expansions.conditions_for(%w[BCP], [ promo, pod, jyhad, lk ])
  end

  test "conditions narrow V5 by segment" do
    v5 = SourceSet.new(id: 7, abbrev: "V5", full_name: "Fifth Edition", release_date: Date.new(2020, 11, 30))

    assert_equal [ [ 7, %w[PL], nil ] ], Catalog::Expansions.conditions_for(%w[5TH24-LAS], [ v5 ])
    assert_equal [ [ 7, nil, %w[PL PH SoNY NBr] ] ], Catalog::Expansions.conditions_for(%w[5TH20], [ v5 ])
  end

  test "options with no source resolve to no conditions" do
    sets = PRODUCT_SETS.each_with_index.map do |(abbrev, name, date, _), id|
      SourceSet.new(id:, abbrev:, full_name: name, release_date: Date.parse(date))
    end

    %w[NB26 UNL ANT19].each do |key|
      assert_equal [], Catalog::Expansions.conditions_for([ key ], sets), key
    end
  end
end
