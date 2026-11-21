require "test_helper"

class Catalog::DatasetBuilderTest < ActiveSupport::TestCase
  CRYPT_HEADER = "\"Id\",\"Name\",\"Aka\",\"Type\",\"Clan\",\"Path\",\"Adv\",\"Group\",\"Capacity\",\"Disciplines\"," \
                 "\"Card Text\",\"Set\",\"Title\",\"Banned\",\"Artist\"\n".freeze

  def build(overrides = {})
    tables = catalog_fixture_entries.merge(overrides).to_h { |name, bytes| [ name, Catalog::CsvTable.parse(name, bytes) ] }
    Catalog::DatasetBuilder.new(tables).build
  end

  def card(dataset, id) = dataset.cards.find { |card| card[:id] == id }
  def set(dataset, abbrev) = dataset.sets.find { |set| set[:abbrev] == abbrev }
  def attributes(dataset, id) = dataset.card_attributes.select { |card_id, _, _| card_id == id }.map { |_, c, v| [ c, v ] }
  def printing(dataset, id, abbrev) = dataset.printings.find { |p| p[:card_id] == id && p[:abbrev] == abbrev }

  test "valid fixtures give crypt and library cards with ID, name, text and attributes (CAT-01)" do
    dataset = build

    assert dataset.success?, dataset.errors.inspect
    assert_equal [ 200001, 200002, 200003, 200004, 200005, 200006 ],
                 dataset.cards.select { _1[:kind] == "crypt" }.map { _1[:id] }
    assert_equal [ 100001, 100002, 100003, 100004, 100005, 100006 ],
                 dataset.cards.select { _1[:kind] == "library" }.map { _1[:id] }

    celeste = card(dataset, 200002)
    assert_equal "Céleste Ancien", celeste[:name]
    assert_equal "Advanced, Camarilla prince: +1 bleed.", celeste[:text]
    assert_equal 7, celeste[:capacity]
    assert_equal "5", celeste[:crypt_group]
    assert celeste[:advanced]
    assert_equal [ [ "sect", "camarilla" ], [ "title", "prince" ], [ "trait", "advanced" ] ], attributes(dataset, 200002)
    assert_equal [ [ 200002, "ani", "inferior" ], [ 200002, "aus", "superior" ], [ 200002, "cel", "inferior" ],
                   [ 200002, "pre", "superior" ] ], dataset.card_disciplines.select { _1.first == 200002 }
    assert_equal "ANY", card(dataset, 200005)[:crypt_group]

    magnum = card(dataset, 100001)
    assert_equal "Weapon: gun.\nStrike: 2R damage, with 1 optional maneuver each combat.", magnum[:text]
    assert_equal "2", magnum[:pool_cost]
    assert_equal "X", card(dataset, 100003)[:blood_cost]
    assert card(dataset, 100002)[:burn_option]
    assert card(dataset, 100003)[:burn_option]
    assert_not magnum[:burn_option]
    assert_equal [ [ 100002, "Action Modifier" ], [ 100002, "Reaction" ] ], dataset.card_card_types.select { _1.first == 100002 }
    assert_equal [ [ 100002, "pot", 1 ], [ 100002, "pre", 1 ] ], dataset.card_discipline_requirements.select { _1.first == 100002 }
    assert_equal [ [ 100003, "spi", 1 ], [ 100003, "ani", 2 ] ], dataset.card_discipline_requirements.select { _1.first == 100003 }
    assert_equal [ [ 100003, "Tremere" ], [ 100003, "Tremere antitribu" ] ], dataset.card_clans.select { _1.first == 100003 }
  end

  test "meta requirement is associated by ID (CAT-02)" do
    dataset = build

    assert_equal "justicar,inner circle", card(dataset, 100003)[:requirement]
    assert_equal [ [ "title", "justicar" ], [ "title", "inner circle" ], [ "trait", "burn_option" ] ], attributes(dataset, 100003)
    assert_equal [ [ "sect", "sabbat" ], [ "trait", "burn_option" ] ], attributes(dataset, 100002)
    assert_equal [ [ "trait", "non-anarch" ], [ "title", "titled" ], [ "trait", "banned" ] ], attributes(dataset, 100005)
    assert_nil card(dataset, 100001)[:requirement]
  end

  test "printings keep set, segments and quantity; artists stay on the card (CAT-03)" do
    dataset = build

    assert_equal [ [ "C", nil ], [ "B", "2" ] ], printing(dataset, 200001, "KoT")[:segments]
    assert_equal [ [ "DTC", nil ] ], printing(dataset, 200001, "POD")[:segments]
    assert_equal [ [ "C", "½" ] ], printing(dataset, 200005, "EK")[:segments]
    assert_equal [ [ "SoNY", "1" ], [ "NBr", "1" ], [ "PH", "1" ] ], printing(dataset, 100004, "V5")[:segments]
    assert_equal [ [ 200002, "Ken Meyer, Jr.", 1 ], [ 200002, "Other Artist", 2 ] ],
                 dataset.card_artists.select { _1.first == 200002 }
    assert_equal [ [ 100001, "Né Né Thomas", 1 ], [ 100001, "Greg Simanson", 2 ] ],
                 dataset.card_artists.select { _1.first == 100001 }
    assert_includes dataset.artists, "Ken Meyer, Jr."
  end

  test "meta ID missing from the library is an error with file, line and ID (CAT-06)" do
    meta = catalog_fixture_entries["vteslibmeta.csv"] + "\"199999\",\"Ghost\",\"sabbat\"\n"
    dataset = build("vteslibmeta.csv" => meta)

    assert_not dataset.success?
    assert_equal [ Catalog::ImportError.new(key: :unknown_card, file: "vteslibmeta.csv", line: 7, card_id: 199999) ], dataset.errors
  end

  test "several row errors are reported together" do
    crypt = CRYPT_HEADER +
      "\"200001\",\"First\",\"\",\"Vampire\",\"Brujah\",\"\",\"\",\"1\",\"3\",\"pot\",\"Anarch: x\",\"Jyhad:U\",\"\",\"\",\"\"\n" \
      "\"200001\",\"Duplicate\",\"\",\"Vampire\",\"Brujah\",\"\",\"\",\"1\",\"3\",\"pot\",\"Anarch: x\",\"Jyhad:U\",\"\",\"\",\"\"\n" \
      "\"200010\",\"\",\"\",\"Vampire\",\"Brujah\",\"\",\"\",\"1\",\"3\",\"pot\",\"Anarch: x\",\"Jyhad:U\",\"\",\"\",\"\"\n" \
      "\"200011\",\"Capacity\",\"\",\"Vampire\",\"Brujah\",\"\",\"\",\"1\",\"three\",\"pot\",\"Anarch: x\",\"Jyhad:U\",\"\",\"\",\"\"\n" \
      "\"200012\",\"Discipline\",\"\",\"Vampire\",\"Brujah\",\"\",\"\",\"1\",\"3\",\"pot xyz\",\"Anarch: x\",\"Jyhad:U\",\"\",\"\",\"\"\n" \
      "\"200013\",\"Set\",\"\",\"Vampire\",\"Brujah\",\"\",\"\",\"1\",\"3\",\"pot\",\"Anarch: x\",\"Jyhad:U#2\",\"\",\"\",\"\"\n" \
      "\"20x014\",\"Id\",\"\",\"Vampire\",\"Brujah\",\"\",\"\",\"1\",\"3\",\"pot\",\"Anarch: x\",\"Jyhad:U\",\"\",\"\",\"\"\n"

    dataset = build("vtescrypt.csv" => crypt)

    file = "vtescrypt.csv"
    assert_equal [
      Catalog::ImportError.new(key: :duplicate_id, file:, line: 3, card_id: 200001),
      Catalog::ImportError.new(key: :empty_name, file:, line: 4, card_id: 200010),
      Catalog::ImportError.new(key: :invalid_capacity, file:, line: 5, card_id: 200011, value: "three"),
      Catalog::ImportError.new(key: :unknown_discipline, file:, line: 6, card_id: 200012, value: "xyz"),
      Catalog::ImportError.new(key: :invalid_set, file:, line: 7, card_id: 200013, value: "Jyhad:U#2"),
      Catalog::ImportError.new(key: :invalid_id, file:, line: 8, value: "20x014")
    ], dataset.errors
  end

  test "duplicate ID across crypt and library is an error" do
    lib = catalog_fixture_entries["vteslib.csv"] +
      "\"200001\",\"Clash\",\"\",\"Master\",\"\",\"\",\"\",\"1\",\"\",\"\",\"\",\"x\",\"\",\"Jyhad:C\",\"\",\"\",\"\"\n"

    assert_includes build("vteslib.csv" => lib).errors,
                    Catalog::ImportError.new(key: :duplicate_id, file: "vteslib.csv", line: 9, card_id: 200001)
  end

  test "POD and Promo-20221101 become derived sets without date and without warning" do
    dataset = build

    %w[POD Promo-20221101 Promo PROMO].each do |abbrev|
      assert_equal({ vekn_id: nil, abbrev:, full_name: nil, release_date: nil, company: nil, derived: true }, set(dataset, abbrev))
      assert_not_includes dataset.warnings.map(&:value), abbrev
    end
    assert_equal false, set(dataset, "Promo-20080203")[:derived]
    assert_equal Date.new(2008, 2, 3), set(dataset, "Promo-20080203")[:release_date]
  end

  test "an unmapped Abbrev gives one warning naming it and the data stays valid (Q17=A, CAT-30)" do
    dataset = build

    assert dataset.success?
    assert_equal [ Catalog::ImportError.new(key: :unmapped_set, file: "vtessets.csv", value: "XYZ") ],
                 dataset.warnings.select { _1.key == :unmapped_set }
    assert printing(dataset, 200006, "XYZ")
  end

  test "an unlisted V5 segment gives one warning naming it and resolves to 5TH20 (Q18)" do
    dataset = build
    v5 = set(dataset, "V5")

    assert_equal [ Catalog::ImportError.new(key: :unlisted_v5_segment, value: "PX") ],
                 dataset.warnings.select { _1.key == :unlisted_v5_segment }
    assert_equal [ [ "PX", "1" ] ], printing(dataset, 200006, "V5")[:segments]
    assert_equal %w[5TH20], Catalog::Expansions.keys_for(abbrev: "V5", full_name: v5[:full_name],
                                                         release_date: v5[:release_date], segment: "PX")
  end

  test "Imbued crypt card has the sect imbued (CAT-29)" do
    assert_equal [ [ "sect", "imbued" ] ], attributes(build, 200004)
  end

  test "crypt card without a recognized sect has no sect" do
    assert_equal [ [ "trait", "banned" ] ], attributes(build, 200006)
  end

  test "empty fields become nil (CAT-20) and values are stripped" do
    dataset = build
    vigil = card(dataset, 200004)

    assert_nil vigil[:aka]
    assert_nil vigil[:banned]
    assert_nil vigil[:path]
    assert_nil card(dataset, 100001)[:blood_cost]
    assert_nil card(dataset, 100001)[:library_capacity]
    assert_equal [], dataset.card_artists.select { _1.first == 200004 }
    assert_equal [ [ 200006, "Hecata" ] ], dataset.card_clans.select { _1.first == 200006 }
    assert_equal "Paradox Interactive AB", set(dataset, "V5")[:company]
  end

  test "library Path and Capacity are preserved" do
    devotion = card(build, 100004)

    assert_equal "Caine", devotion[:path]
    assert_equal "+1", devotion[:library_capacity]
    assert_equal "1", devotion[:conviction_cost]
  end

  test "disciplines in use are listed with their names" do
    assert_includes build.disciplines, [ "aus", "Auspex" ]
    assert_includes build.disciplines, [ "spi", "Spiritus" ]
  end
end
