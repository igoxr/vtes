require "test_helper"

class CollectionCsvRoundTripTest < ActionDispatch::IntegrationTest
  test "export, empty, import and confirm restores the same collection (COL-09, D1:B)" do
    user = users(:one)
    v5 = CardSet.create!(abbrev: "V5", vekn_id: 1, release_date: Date.new(2020, 11, 30))
    kot = CardSet.create!(abbrev: "KoT", vekn_id: 2, release_date: Date.new(2002, 1, 1))
    abactor = Card.create!(id: 100_001, kind: :library, name: "Abactor, the \"Quoted\"", card_type: "Action")
    anson_base = Card.create!(id: 200_001, kind: :crypt, name: "Anson", card_type: "Vampire", crypt_group: "3")
    anson_adv = Card.create!(id: 200_002, kind: :crypt, name: "Anson", card_type: "Vampire", crypt_group: "3", advanced: true)
    abactor_v5 = Printing.create!(card: abactor, card_set: v5)
    base_kot = Printing.create!(card: anson_base, card_set: kot)
    adv_kot = Printing.create!(card: anson_adv, card_set: kot)
    CollectionItem.create!(user:, printing: abactor_v5, quantity: 2)
    CollectionItem.create!(user:, printing: abactor_v5, quantity: 5, condition: "near_mint", language: "pt")
    CollectionItem.create!(user:, printing: base_kot, quantity: 1, condition: "damaged", language: "en")
    CollectionItem.create!(user:, printing: adv_kot, quantity: 9999, language: "fr")
    CollectionItem.create!(user:, printing: adv_kot, quantity: 4, condition: "heavily_played")
    original = CollectionItem.where(user:).pluck(:printing_id, :condition, :language, :quantity).sort
    assert_equal 5, original.size

    sign_in_as user
    get collection_export_path(format: :csv)
    csv = response.body
    CollectionItem.where(user:).delete_all

    Tempfile.create([ "export", ".csv" ]) do |file|
      file.binmode
      file.write(csv)
      file.flush
      post collection_import_path, params: { file: Rack::Test::UploadedFile.new(file.path, "text/csv") }
    end
    assert_redirected_to collection_import_path
    assert_equal 0, CollectionImport.find_by!(user:).rejected_rows.count
    post confirm_collection_import_path

    assert_equal original, CollectionItem.where(user:).pluck(:printing_id, :condition, :language, :quantity).sort
    assert_equal 0, CollectionImport.find_by!(user:).rejected_rows.count
  end

  test "LAY-12 the exported CSV carries the real columns and is accepted back, card_id optional" do
    user = users(:one)
    v5 = CardSet.create!(abbrev: "V5", vekn_id: 1, release_date: Date.new(2020, 11, 30))
    printing = Printing.create!(card: Card.create!(id: 100_001, kind: :library, name: "Abactor", card_type: "Action"), card_set: v5)
    CollectionItem.create!(user:, printing:, quantity: 2)
    sign_in_as user

    get collection_export_path(format: :csv)
    assert_equal "set_abbrev,card_name,quantity,condition,language,card_id", response.body.lines.first.chomp

    Tempfile.create([ "no_card_id", ".csv" ]) do |file|
      file.write("set_abbrev,card_name,quantity,condition,language\nV5,Abactor,3,,\n")
      file.flush
      post collection_import_path, params: { file: Rack::Test::UploadedFile.new(file.path, "text/csv") }
    end
    assert_redirected_to collection_import_path
    assert_equal 2, CollectionItem.find_by!(user:).quantity, "nothing changes before the confirmation"
    post confirm_collection_import_path

    assert_equal 3, CollectionItem.find_by!(user:).quantity
  end
end
