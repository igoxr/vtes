require "test_helper"

class Collection::CsvExportTest < ActiveSupport::TestCase
  setup do
    @v5 = CardSet.create!(abbrev: "V5", vekn_id: 1, release_date: Date.new(2020, 11, 30))
    @kot = CardSet.create!(abbrev: "KoT", vekn_id: 2, release_date: Date.new(2002, 1, 1))
    abactor = Card.create!(id: 100_001, kind: :library, name: "Abactor", card_type: "Action")
    ebano = Card.create!(id: 100_003, kind: :library, name: "Ébano, the Dark", card_type: "Master")
    anson_base = Card.create!(id: 200_001, kind: :crypt, name: "Anson", card_type: "Vampire", crypt_group: "3")
    anson_adv = Card.create!(id: 200_002, kind: :crypt, name: "Anson", card_type: "Vampire", crypt_group: "3", advanced: true)
    @abactor_v5 = Printing.create!(card: abactor, card_set: @v5)
    @abactor_kot = Printing.create!(card: abactor, card_set: @kot)
    @ebano_v5 = Printing.create!(card: ebano, card_set: @v5)
    @base_kot = Printing.create!(card: anson_base, card_set: @kot)
    @adv_kot = Printing.create!(card: anson_adv, card_set: @kot)

    @user = users(:one)
    add(@user, @ebano_v5, 4, "damaged", "it")
    add(@user, @abactor_v5, 3, "near_mint", "en")
    add(@user, @abactor_kot, 1, "", "")
    add(@user, @base_kot, 2, "lightly_played", "pt")
    add(@user, @adv_kot, 1, "", "")
    add(users(:two), @abactor_v5, 9, "", "")
  end

  def add(user, printing, quantity, condition, language)
    CollectionItem.create!(user:, printing:, quantity:, condition:, language:)
  end

  test "exports the user's items in listing order, quoting commas and keeping UTF-8" do
    expected = <<~CSV
      set_abbrev,card_name,quantity,condition,language,card_id
      KoT,Abactor,1,,,100001
      V5,Abactor,3,near_mint,en,100001
      KoT,Anson,1,,,200002
      KoT,Anson,2,lightly_played,pt,200001
      V5,"Ébano, the Dark",4,damaged,it,100003
    CSV

    csv = Collection::CsvExport.new(@user).to_csv

    assert_equal expected, csv
    assert_equal Encoding::UTF_8, csv.encoding
    assert csv.valid_encoding?
  end

  test "an empty collection exports only the header" do
    users(:two).collection_items.delete_all

    assert_equal "set_abbrev,card_name,quantity,condition,language,card_id\n", Collection::CsvExport.new(users(:two)).to_csv
  end

  test "another user's items never appear" do
    csv = Collection::CsvExport.new(users(:two)).to_csv

    assert_equal "set_abbrev,card_name,quantity,condition,language,card_id\nV5,Abactor,9,,,100001\n", csv
  end

  test "every exported row has card_id and resolves back to the item's own printing" do
    rows = CSV.parse(Collection::CsvExport.new(@user).to_csv, headers: true)
    references = rows.map do |row|
      assert_match(/\A\d+\z/, row["card_id"])
      Collection::PrintingReference::Reference.new(set_abbrev: row["set_abbrev"], card_id: Integer(row["card_id"], 10), card_name: row["card_name"])
    end

    resolved = Collection::PrintingReference.resolve(references)

    assert_equal [ @abactor_kot, @abactor_v5, @adv_kot, @base_kot, @ebano_v5 ], references.map { |reference| resolved.fetch(reference) }
  end
end
