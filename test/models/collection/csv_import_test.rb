require "test_helper"

class Collection::CsvImportTest < ActiveSupport::TestCase
  HEADER = "set_abbrev,card_name,quantity,condition,language\n".freeze
  HEADER_WITH_ID = "set_abbrev,card_name,quantity,condition,language,card_id\n".freeze

  Upload = Struct.new(:bytes) do
    def size = bytes.bytesize
    def read = bytes.dup
  end

  # Reports its size but fails if read: proves the size is checked first.
  Unreadable = Struct.new(:size) do
    def read = raise("the upload was read before the size check")
  end

  setup do
    v5 = CardSet.create!(abbrev: "V5", vekn_id: 1, release_date: Date.new(2020, 11, 30))
    kot = CardSet.create!(abbrev: "KoT", vekn_id: 2, release_date: Date.new(2002, 1, 1))
    abactor = Card.create!(id: 100_001, kind: :library, name: "Abactor", card_type: "Action")
    anson_base = Card.create!(id: 200_001, kind: :crypt, name: "Anson", card_type: "Vampire", crypt_group: "3")
    anson_adv = Card.create!(id: 200_002, kind: :crypt, name: "Anson", card_type: "Vampire", crypt_group: "3", advanced: true)
    @abactor_v5 = Printing.create!(card: abactor, card_set: v5)
    @base_kot = Printing.create!(card: anson_base, card_set: kot)
    @adv_kot = Printing.create!(card: anson_adv, card_set: kot)
  end

  def import(text)
    Collection::CsvImport.call(Upload.new(text.b))
  end

  def rows_of(body, header: HEADER)
    result = import(header + body)
    assert result.success?, -> { "expected success, got #{result.errors.inspect}" }
    result.rows
  end

  def row_errors(body, header: HEADER)
    rows_of(body, header:).map(&:errors)
  end

  def assert_file_rejected(result, key, value: nil)
    assert_not result.success?
    assert_equal [ key ], result.errors.map(&:key)
    assert_equal value, result.errors.first.value if value
    assert_equal [], result.rows
  end

  # File rejected (COL-08)

  test "a missing file is rejected" do
    assert_file_rejected Collection::CsvImport.call(nil), :missing_file
  end

  test "a file over 5 MiB is rejected before being read" do
    assert_file_rejected Collection::CsvImport.call(Unreadable.new(5 * 1024 * 1024 + 1)), :file_too_large
  end

  test "a file of exactly 5 MiB is accepted" do
    prefix = HEADER + "V5,"
    suffix = ",1,,\n"
    text = prefix + ("x" * (5 * 1024 * 1024 - prefix.bytesize - suffix.bytesize)) + suffix
    assert_equal 5 * 1024 * 1024, text.bytesize

    result = import(text)

    assert result.success?
    assert_equal 1, result.rows.size
  end

  test "more than 10,000 data rows are rejected and exactly 10,000 are accepted" do
    row = "V5,Abactor,1,,\n"

    assert_file_rejected import(HEADER + row * 10_001), :too_many_rows

    accepted = import(HEADER + row * 10_000)
    assert accepted.success?
    assert_equal 10_000, accepted.rows.size
  end

  test "invalid UTF-8 is rejected" do
    assert_file_rejected import(HEADER + "V5,Ab\xFFactor,1,,\n"), :invalid_encoding
  end

  test "a malformed quote is rejected" do
    assert_file_rejected import(HEADER + "V5,\"Abactor,1,,\n"), :malformed_csv
  end

  test "a row with 4 fields is rejected" do
    assert_file_rejected import(HEADER + "V5,Abactor,1,,\nV5,Abactor,1\n"), :malformed_row
  end

  test "a missing required column is rejected" do
    assert_file_rejected import("set_abbrev,card_name,condition,language\nV5,Abactor,,\n"), :missing_column, value: "quantity"
  end

  test "a duplicated column is rejected" do
    assert_file_rejected import("set_abbrev,card_name,quantity,condition,language,language\nV5,Abactor,1,,,\n"), :duplicate_column, value: "language"
  end

  # Rows (COL-07, COL-12)

  test "a BOM is accepted and an extra column becomes a warning" do
    result = import("﻿set_abbrev,card_name,quantity,condition,language,notes\nV5,Abactor,1,,,mine\n")

    assert result.success?
    assert_equal [ [ :extra_column, "notes" ] ], result.warnings.map { |warning| [ warning.key, warning.value ] }
    assert_equal [ @abactor_v5.id ], result.rows.map(&:printing_id)
  end

  test "files with and without the card_id column both succeed with no warning" do
    with_id = import(HEADER_WITH_ID + "V5,Abactor,1,,,100001\n")
    without_id = import(HEADER + "V5,Abactor,1,,\n")

    [ with_id, without_id ].each do |result|
      assert result.success?
      assert_equal [], result.warnings
      assert_equal [ @abactor_v5.id ], result.rows.map(&:printing_id)
    end
  end

  test "a valid row keeps its line and stripped values and resolves to its printing" do
    row = rows_of(" V5 , Abactor , 3 , Near_Mint , EN \n").sole

    assert_equal Collection::CsvImport::Row.new(line: 2, set_abbrev: "V5", card_name: "Abactor", quantity: "3", condition: "Near_Mint",
                                                language: "EN", card_id: "", printing_id: @abactor_v5.id, errors: []), row
    assert row.valid?
  end

  test "a filled card_id resolves each printing of a same-set homonym pair" do
    rows = rows_of("KoT,Anson,1,,,200002\nKoT,Anson,1,,,200001\n", header: HEADER_WITH_ID)

    assert_equal [ @adv_kot.id, @base_kot.id ], rows.map(&:printing_id)
    assert_equal [ [], [] ], rows.map(&:errors)
  end

  test "a malformed card_id is invalid and never resolved" do
    row = rows_of("V5,Abactor,1,,,12a\n", header: HEADER_WITH_ID).sole

    assert_equal [ :card_id_invalid ], row.errors
    assert_nil row.printing_id
  end

  test "a blank card_name is valid with card_id and blank without it" do
    assert_equal [ [], [ :card_name_blank ] ], row_errors("V5,,1,,,100001\nV5,,1,,,\n", header: HEADER_WITH_ID)
  end

  test "quantity must be an integer from 1 to 9999" do
    errors = row_errors(%w[0 -1 1.5 abc 10000].map { |quantity| "V5,Abactor,#{quantity},,\n" }.join + "V5,Abactor,,,\n")

    assert_equal [ [ :quantity_invalid ] ] * 6, errors
  end

  test "quantity bounds 1 and 9999 are valid" do
    assert_equal [ [], [] ], row_errors("V5,Abactor,1,,\nV5,Abactor,9999,damaged,\n")
  end

  test "condition is one of the approved tokens, case-insensitive" do
    assert_equal [ [ :condition_invalid ], [] ], row_errors("V5,Abactor,1, NM ,\nV5,Abactor,1,Near_Mint,\n")
  end

  test "language is one of the approved tokens" do
    assert_equal [ [ :language_invalid ], [] ], row_errors("V5,Abactor,1,,jp\nV5,Abactor,1,,pt\n")
  end

  test "blank set and blank name are reported" do
    assert_equal [ [ :set_abbrev_blank ], [ :card_name_blank ] ], row_errors(",Abactor,1,,\nV5,,1,,\n")
  end

  test "an unknown set or card is not found" do
    rows = rows_of("XX,Abactor,1,,,\nV5,Nope,1,,,\nV5,Abactor,1,,,999999\n", header: HEADER_WITH_ID)

    assert_equal [ [ :printing_not_found ] ] * 3, rows.map(&:errors)
    assert_equal [ nil, nil, nil ], rows.map(&:printing_id)
  end

  test "a homonym referenced by plain name is ambiguous and not associated" do
    row = rows_of("KoT,Anson,1,,\n").sole

    assert_equal [ :printing_ambiguous ], row.errors
    assert_nil row.printing_id
  end

  test "a row with several problems lists every key" do
    row = rows_of(",,abc,bad,xx\n").sole

    assert_equal %i[card_name_blank condition_invalid language_invalid quantity_invalid set_abbrev_blank], row.errors.sort
  end

  test "line numbers are physical lines, counting quoted multi-line fields" do
    rows = rows_of("V5,Abactor,1,,\nV5,\"Multi\nline\",1,,\nV5,Abactor,2,,\n")

    assert_equal [ 2, 3, 5 ], rows.map(&:line)
    assert_equal "Multi\nline", rows[1].card_name
  end

  # Duplicates (COL-10, D2:A)

  test "two rows of one key are both valid" do
    assert_equal [ [], [] ], row_errors("V5,Abactor,2,,\nV5,Abactor,3,,\n")
  end

  test "rows of one key summing exactly 9999 are valid" do
    assert_equal [ [], [] ], row_errors("V5,Abactor,9998,,\nV5,Abactor,1,,\n")
  end

  test "rows of one key summing past 9999 are all rejected while other keys stay valid" do
    errors = row_errors("V5,Abactor,9999,,\nV5,Abactor,1,,\nV5,Abactor,4,damaged,\nV5,Abactor,5,,\n")

    assert_equal [ [ :quantity_total_exceeded ], [ :quantity_total_exceeded ], [], [ :quantity_total_exceeded ] ], errors
  end

  test "a printing referenced by card_id and by name, with token case differences, is one key" do
    errors = row_errors("V5,Abactor,9999,near_mint,EN,\nV5,,1,NEAR_MINT,en,100001\n", header: HEADER_WITH_ID)

    assert_equal [ [ :quantity_total_exceeded ] ] * 2, errors
  end

  test "a header-only file succeeds with zero rows" do
    result = import(HEADER)

    assert result.success?
    assert_equal [], result.rows
  end
end
