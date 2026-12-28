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

  def library_csv_with(changes)
    rows = CSV.parse(catalog_fixture_entries.fetch("vteslib.csv").force_encoding("UTF-8"), headers: true)
    rows.each { |row| row["Banned"] = changes[row["Id"]] if changes.key?(row["Id"]) }
    rows.to_csv
  end

  def published = [ Banlist.order(:id).map(&:attributes), Banlist::Entry.order(:id).map(&:attributes), Card.order(:id).map { [ _1.id, _1.banned ] } ]

  test "FMT-33 a card in the file without its ban is lifted in the year of the import" do
    assert import_catalog_fixture.success?

    travel_to Date.new(2031, 5, 2) do
      assert import_catalog_fixture("vteslib.csv" => library_csv_with("100005" => "")).success?
    end

    assert_equal({ 200_006 => 2020 }, Banlist.current.active_years)
    assert_equal [ 1995, 2031 ], Banlist.current.entries.find_by!(card_id: 100_005).values_at(:banned_year, :lifted_year)

    assert import_catalog_fixture.success?
    assert_equal [ [ 1995, nil ] ], Banlist.current.entries.where(card_id: 100_005).pluck(:banned_year, :lifted_year)
  end

  test "FMT-34 a file marking no card as banned is refused and nothing changes" do
    assert import_catalog_fixture.success?
    before = published
    crypt = crypt_csv_with("200006", "")

    result = import_catalog_fixture("vtescrypt.csv" => crypt, "vteslib.csv" => library_csv_with("100005" => ""))

    assert_not result.success?
    assert_equal [ :all_bans_missing ], result.errors.map(&:key)
    assert_equal before, published
  end

  test "FMT-35 a ban that is not a four digit year refuses the whole file" do
    assert import_catalog_fixture.success?
    before = published

    %w[abc 95 20200 20-0].each do |value|
      result = import_catalog_fixture("vteslib.csv" => library_csv_with("100005" => value))

      assert_not result.success?, value
      assert_equal [ :invalid_ban_year ], result.errors.map(&:key), value
    end
    assert_equal before, published
  end

  test "FMT-22 the run names the cards banned and lifted" do
    assert import_catalog_fixture.success?
    csv = library_csv_with("100005" => "")
    crypt = crypt_csv_with("200001", "2027")

    result = import_catalog_fixture("vteslib.csv" => csv, "vtescrypt.csv" => crypt)

    message = result.full_messages.grep(/banlist/).sole
    assert_includes message, "banidas: #{Card.find(200_001).name}"
    assert_includes message, "liberadas: #{Card.find(100_005).name}"
    assert_empty import_catalog_fixture("vteslib.csv" => csv, "vtescrypt.csv" => crypt).full_messages.grep(/banlist/)
  end
end
