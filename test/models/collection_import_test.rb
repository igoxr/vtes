require "test_helper"

class CollectionImportTest < ActiveSupport::TestCase
  HEADER = "set_abbrev,card_name,quantity,condition,language,card_id\n".freeze

  Upload = Struct.new(:bytes) do
    def size = bytes.bytesize
    def read = bytes.dup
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

    @one = users(:one)
    @two = users(:two)
    CollectionItem.create!(user: @one, printing: @abactor_v5, quantity: 7)
    CollectionItem.create!(user: @one, printing: @base_kot, quantity: 1, condition: "damaged")
    CollectionItem.create!(user: @two, printing: @abactor_v5, quantity: 3, language: "pt")
  end

  def classify(body, header: HEADER)
    result = Collection::CsvImport.call(Upload.new((header + body).b))
    assert result.success?
    result
  end

  def stage(user, body, header: HEADER, filename: "collection.csv")
    CollectionImport.stage!(user, classify(body, header:), filename:)
  end

  def items_of(user)
    user.collection_items.pluck(:printing_id, :condition, :language, :quantity).sort
  end

  def rows_of(import)
    import.rows.map { |row| row.attributes.slice(*%w[line set_abbrev card_name quantity condition language card_id printing_id error_keys]) }
  end

  MIXED = "V5,Abactor,2,Near_Mint,EN,\n" \
          "V5,,3,near_mint,en,100001\n" \
          "KoT,Anson,1,,,200002\n" \
          "KoT,Anson,1,,,\n" \
          "V5,\"Abactor, again\",abc,bad,,\n".freeze

  # Stage (COL-12)

  test "staging stores every row with its raw values, printing and errors as pending, leaving the collection unchanged" do
    before = items_of(@one)

    import = stage(@one, "V5,Abactor,2,Near_Mint,EN,,mine\nKoT,Anson,1,,,200002,\nKoT,Anson,1,,,,\nV5,Abactor,abc,bad,,,\n",
                   header: HEADER.chomp + ",notes\n", filename: "mine.csv")

    assert import.pending?
    assert_equal @one, import.user
    assert_equal "mine.csv", import.filename
    assert_equal "notes", import.warnings_text
    assert_equal [
      { "line" => 2, "set_abbrev" => "V5", "card_name" => "Abactor", "quantity" => "2", "condition" => "Near_Mint", "language" => "EN",
        "card_id" => "", "printing_id" => @abactor_v5.id, "error_keys" => "" },
      { "line" => 3, "set_abbrev" => "KoT", "card_name" => "Anson", "quantity" => "1", "condition" => "", "language" => "",
        "card_id" => "200002", "printing_id" => @adv_kot.id, "error_keys" => "" },
      { "line" => 4, "set_abbrev" => "KoT", "card_name" => "Anson", "quantity" => "1", "condition" => "", "language" => "",
        "card_id" => "", "printing_id" => nil, "error_keys" => "printing_ambiguous" },
      { "line" => 5, "set_abbrev" => "V5", "card_name" => "Abactor", "quantity" => "abc", "condition" => "bad", "language" => "",
        "card_id" => "", "printing_id" => @abactor_v5.id, "error_keys" => "quantity_invalid condition_invalid" }
    ], rows_of(import)
    assert_equal before, items_of(@one)
  end

  test "staging again replaces the user's previous import, pending or applied, and never another user's" do
    first = stage(@one, "V5,Abactor,1,,,\n")
    other = stage(@two, "KoT,Anson,1,,,200001\n")

    second = stage(@one, "KoT,Anson,2,,,200002\nKoT,Anson,1,,,\n")
    assert_not CollectionImport.exists?(first.id)
    assert_equal [ second ], CollectionImport.where(user: @one).to_a
    assert_equal [ 2, 3 ], second.rows.pluck(:line)
    assert_equal 0, CollectionImportRow.where(collection_import_id: first.id).count

    assert_equal :applied, second.apply!
    third = stage(@one, "V5,Abactor,4,,,\n")
    assert_equal [ third ], CollectionImport.where(user: @one).to_a
    assert third.pending?

    assert_equal [ [ 2, @base_kot.id ] ], other.reload.rows.pluck(:line, :printing_id)
    assert other.pending?
  end

  # Apply (COL-13, COL-10)

  test "applying replaces the collection with the valid rows, summing a key and normalizing token case" do
    import = stage(@one, MIXED)

    assert_equal :applied, import.apply!

    assert_equal [ [ @abactor_v5.id, "near_mint", "en", 5 ], [ @adv_kot.id, "", "", 1 ] ].sort, items_of(@one)
    assert import.reload.applied?
    assert_equal [ 5, 6 ], import.rejected_rows.pluck(:line)
    assert_equal [ "printing_ambiguous", "quantity_invalid condition_invalid printing_not_found" ], import.rejected_rows.pluck(:error_keys)
    assert_equal [ [ @abactor_v5.id, "", "pt", 3 ] ], items_of(@two)
  end

  test "rejected_csv lists each rejected line with its values and errors" do
    import = stage(@one, MIXED)
    import.apply!

    assert_equal <<~CSV, import.rejected_csv
      line,set_abbrev,card_name,quantity,condition,language,card_id,errors
      5,KoT,Anson,1,,,,printing_ambiguous
      6,V5,"Abactor, again",abc,bad,,,quantity_invalid condition_invalid printing_not_found
    CSV
  end

  # Edges (COL-12, COL-13)

  test "applying a header-only import empties the collection" do
    import = stage(@one, "")

    assert_equal 0, import.rows.count
    assert_equal :applied, import.apply!
    assert_equal [], items_of(@one)
    assert_equal [ [ @abactor_v5.id, "", "pt", 3 ] ], items_of(@two)
  end

  test "a second confirm, even from a stale copy, is already applied and changes nothing" do
    import = stage(@one, "V5,Abactor,2,,,\n")
    other_tab = CollectionImport.find(import.id)

    assert_equal :applied, import.apply!
    CollectionItem.create!(user: @one, printing: @base_kot, quantity: 4)
    after_first = items_of(@one)

    assert_equal :already_applied, import.apply!
    assert_equal :already_applied, other_tab.apply!
    assert_equal after_first, items_of(@one)
  end

  test "a valid row whose printing was deleted makes the preview stale and the collection unchanged" do
    import = stage(@one, "V5,Abactor,2,,,\nKoT,Anson,1,,,200002\n")
    before = items_of(@one)
    @adv_kot.delete

    assert_nil import.rows.find_by(line: 3).printing_id
    assert_equal :stale, import.apply!
    assert_equal before, items_of(@one)
    assert import.reload.pending?
  end

  test "cancelling a pending import removes it and leaves the collection unchanged" do
    import = stage(@one, MIXED)
    before = items_of(@one)

    import.destroy

    assert_not CollectionImport.exists?(import.id)
    assert_equal 0, CollectionImportRow.where(collection_import_id: import.id).count
    assert_equal before, items_of(@one)
  end

  # Atomicity and lock (COL-13, COL-12)

  def failing(klass, method)
    klass.define_singleton_method(method) { |*, **| raise "boom" }
    yield
  ensure
    klass.singleton_class.remove_method(method)
  end

  test "an insert failure after the delete rolls the whole apply back" do
    import = stage(@one, MIXED)
    before = items_of(@one)

    error = failing(CollectionItem, :insert_all!) { assert_raises(RuntimeError) { import.apply! } }

    assert_equal "boom", error.message
    assert_equal before, items_of(@one)
    assert import.reload.pending?
    assert_equal 5, import.rows.count
  end

  test "apply locks the user row inside the transaction, so the lock lasts until commit" do
    import = stage(@one, "V5,Abactor,2,,,\n")
    baseline = CollectionImport.connection.open_transactions
    depths = []
    user = import.user
    user.define_singleton_method(:lock!) { |*args| depths << CollectionImport.connection.open_transactions; super(*args) }

    assert_equal :applied, import.apply!

    assert_equal [ baseline + 1 ], depths
  end

  test "a failure while staging keeps the user's previous import and its rows" do
    first = stage(@one, "V5,Abactor,1,,,\nKoT,Anson,1,,,200002\n")
    rows_before = rows_of(first)

    failing(CollectionImportRow, :insert_all!) do
      assert_raises(RuntimeError) { stage(@one, "KoT,Anson,2,,,200002\n") }
    end

    assert_equal [ first ], CollectionImport.where(user: @one).to_a
    assert_equal rows_before, rows_of(first.reload)
    assert first.pending?
  end

  # Report cells (CSV injection)

  test "rejected_csv neutralizes formula-like cells and the report stays re-uploadable" do
    import = stage(@one, "V5,\"=HYPERLINK(\"\"http://x\"\")\",1,,,\n+1,@a,-3,bad,,\n")
    import.apply!
    report = import.rejected_csv

    lines = report.lines(chomp: true)
    assert_equal "2,V5,\"'=HYPERLINK(\"\"http://x\"\")\",1,,,,printing_not_found", lines[1]
    assert_equal "3,'+1,'@a,'-3,bad,,,quantity_invalid condition_invalid printing_not_found", lines[2]

    again = classify(report.lines.drop(1).join, header: report.lines.first)
    assert_equal [ [ "V5", "=HYPERLINK(\"http://x\")", "1" ], [ "+1", "@a", "-3" ] ], again.rows.map { [ _1.set_abbrev, _1.card_name, _1.quantity ] }
  end
end
