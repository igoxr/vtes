require "test_helper"

class Banlist::SyncTest < ActiveSupport::TestCase
  setup do
    @a = Card.create!(id: 100_900, kind: :library, name: "Ban A", card_type: "Master")
    @b = Card.create!(id: 100_901, kind: :library, name: "Ban B", card_type: "Master")
  end

  def versions = Banlist.order(:version).map { |list| [ list.version, list.current, list.entries.order(:card_id).pluck(:card_id, :banned_year) ] }

  def crypt_csv_with(id, banned)
    rows = CSV.parse(catalog_fixture_entries.fetch("vtescrypt.csv").force_encoding("UTF-8"), headers: true)
    rows.each { _1["Banned"] = banned if _1["Id"] == id }
    rows.to_csv
  end

  test "FMT-32 an import whose bans differ publishes a new version and keeps the previous ones" do
    assert import_catalog_fixture.success?
    first = Banlist.current
    assert_equal({ 100_005 => 1995, 200_006 => 2020 }, first.active_years)
    before = versions.first(first.version)

    assert import_catalog_fixture("vtescrypt.csv" => crypt_csv_with("200001", "2027")).success?

    assert_equal first.version + 1, Banlist.current.version
    assert_equal({ 100_005 => 1995, 200_001 => 2027, 200_006 => 2020 }, Banlist.current.active_years)
    assert_equal before.map { [ _1[0], false, _1[2] ] }, versions.first(first.version)
  end

  test "FMT-32 the version is rolled back with the import that fails after it" do
    Banlist.delete_all
    importer = Catalog::Importer.new(build_catalog_zip)
    importer.define_singleton_method(:replace_precons) { |*| raise "boom" }

    assert_raises(RuntimeError) { importer.call }

    assert_empty Banlist.all
  end

  test "FMT-36 the same bans create no version" do
    assert import_catalog_fixture.success?
    before = versions

    assert import_catalog_fixture.success?
    assert_equal before, versions
  end

  test "FMT-37 the migration publishes version 1 with one entry and its year per banned card" do
    Banlist::Entry.delete_all
    Banlist.delete_all

    Banlist::Backfill.call({ @a.id => 1995, @b.id => 2020 }, source_url: "https://vekn.example", today: Date.new(2026, 12, 28))

    assert_equal [ [ 1, true, [ [ @a.id, 1995 ], [ @b.id, 2020 ] ] ] ], versions
    Banlist::Backfill.call({ @a.id => 2000 }, source_url: nil)
    assert_equal [ [ 1, true, [ [ @a.id, 1995 ], [ @b.id, 2020 ] ] ] ], versions
  end
end
