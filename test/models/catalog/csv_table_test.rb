require "test_helper"

class Catalog::CsvTableTest < ActiveSupport::TestCase
  META = "vteslibmeta.csv"

  def parse(bytes, name: META)
    Catalog::CsvTable.parse(name, bytes.b)
  end

  test "HEADERS holds the real headers of the four entries" do
    assert_equal [ "Id", "Name", "Aka", "Type", "Clan", "Path", "Adv", "Group", "Capacity", "Disciplines",
                   "Card Text", "Set", "Title", "Banned", "Artist" ], Catalog::CsvTable::HEADERS["vtescrypt.csv"]
    assert_equal [ "Id", "Name", "Aka", "Type", "Clan", "Path", "Discipline", "Pool Cost", "Blood Cost",
                   "Conviction Cost", "Burn Option", "Card Text", "Flavor Text", "Set", "Banned", "Artist",
                   "Capacity" ], Catalog::CsvTable::HEADERS["vteslib.csv"]
    assert_equal [ "Id", "Name", "Requirement" ], Catalog::CsvTable::HEADERS[META]
    assert_equal [ "Id", "Abbrev", "Release Date", "Full Name", "Company" ], Catalog::CsvTable::HEADERS["vtessets.csv"]
  end

  test "valid file returns rows with their line numbers, keeping a text field with a newline" do
    table = Catalog::CsvTable.parse("vteslib.csv", catalog_fixture_entries["vteslib.csv"])

    assert table.success?
    assert_equal 6, table.rows.size
    first, second = table.rows
    assert_equal 2, first.line
    assert_equal "100001", first["Id"]
    assert_equal "Weapon: gun.\nStrike: 2R damage, with 1 optional maneuver each combat.", first["Card Text"]
    assert_equal 4, second.line
    assert_equal "Abbot", second["Name"]
  end

  test "invalid UTF-8 is an error naming the file" do
    table = parse("\"Id\",\"Name\",\"Requirement\"\n\"1\",\"Abb\xFFot\",\"\"\n")

    assert_equal [ Catalog::ImportError.new(key: :invalid_encoding, file: META) ], table.errors
    assert_empty table.rows
  end

  test "an unclosed quote is an error naming the file and line" do
    table = parse("\"Id\",\"Name\",\"Requirement\"\n\"1\",\"Abbot\",\"\"\n\"2\",\"Unclosed,\n\"3\",\"Other\",\"\"\n")

    assert_equal [ Catalog::ImportError.new(key: :malformed_csv, file: META, line: 3) ], table.errors
    assert_empty table.rows
  end

  test "a missing column is an error naming the file and column" do
    table = parse("\"Id\",\"Name\"\n\"1\",\"Abbot\"\n")

    assert_equal [ Catalog::ImportError.new(key: :missing_column, file: META, value: "Requirement") ], table.errors
    assert_empty table.rows
  end

  test "a duplicate column is an error" do
    table = parse("\"Id\",\"Name\",\"Requirement\",\"Name\"\n\"1\",\"Abbot\",\"\",\"Abbot\"\n")

    assert_equal [ Catalog::ImportError.new(key: :duplicate_column, file: META, value: "Name") ], table.errors
  end

  test "an extra column is a warning and the rows are kept" do
    table = parse("\"Id\",\"Name\",\"Requirement\",\"Notes\"\n\"1\",\"Abbot\",\"sabbat\",\"n\"\n")

    assert table.success?
    assert_equal [ Catalog::ImportError.new(key: :extra_column, file: META, value: "Notes") ], table.warnings
    assert_equal "sabbat", table.rows.first["Requirement"]
  end

  test "a UTF-8 BOM is ignored" do
    table = parse("﻿\"Id\",\"Name\",\"Requirement\"\n\"1\",\"Abbot\",\"sabbat\"\n")

    assert table.success?
    assert_equal "1", table.rows.first["Id"]
  end

  test "spaces around quoted fields, as in the real vtessets.csv, are accepted; spaces inside quotes are kept" do
    bytes = <<~CSV
      "Id","Abbrev","Release Date","Full Name","Company"
      "300025","DM","20131005","Danse Macabre","White Wolf Entertainment AB"#{' '}
      "310071","Promo-20220730","20220730","2022 European GP Promo", "Paradox Interactive AB"
      "300099","XYZ","20260301","Trailing ","Test"
    CSV
    table = parse(bytes, name: "vtessets.csv")

    assert table.success?
    assert_equal [ "White Wolf Entertainment AB", "Paradox Interactive AB", "Test" ], table.rows.map { |row| row["Company"] }
    assert_equal "Trailing ", table.rows.last["Full Name"]
  end

  test "a row whose length differs from the header is an error with its line" do
    table = parse("\"Id\",\"Name\",\"Requirement\"\n\"1\",\"Abbot\"\n")

    assert_equal [ Catalog::ImportError.new(key: :malformed_row, file: META, line: 2) ], table.errors
  end
end
