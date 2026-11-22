require "test_helper"

class CollectionExportsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @one = users(:one)
    @two = users(:two)
    v5 = CardSet.create!(abbrev: "V5", vekn_id: 1, release_date: Date.new(2020, 11, 30))
    abactor = Card.create!(id: 100_001, kind: :library, name: "Abactor", card_type: "Action")
    anson = Card.create!(id: 200_001, kind: :crypt, name: "Anson", card_type: "Vampire", crypt_group: "3")
    @abactor_v5 = Printing.create!(card: abactor, card_set: v5)
    @anson_v5 = Printing.create!(card: anson, card_set: v5)
    CollectionItem.create!(user: @one, printing: @abactor_v5, quantity: 3, condition: "near_mint", language: "pt")
    CollectionItem.create!(user: @two, printing: @anson_v5, quantity: 9)
  end

  test "exports only the signed-in user's collection as an attached CSV (COL-09)" do
    sign_in_as @one
    get collection_export_path(format: :csv)

    assert_response :success
    assert_equal "text/csv; charset=utf-8", response.content_type
    assert_match(/attachment; filename="collection-\d{4}-\d{2}-\d{2}\.csv"/, response.headers["Content-Disposition"])
    assert_equal Collection::CsvExport.new(@one).to_csv, response.body
    assert_includes response.body, "V5,Abactor,3,near_mint,pt,100001"
    assert_no_match "Anson", response.body
  end

  test "the other user gets their own collection" do
    sign_in_as @two
    get collection_export_path(format: :csv)

    assert_equal Collection::CsvExport.new(@two).to_csv, response.body
    assert_no_match "Abactor", response.body
  end

  test "an empty collection exports the header only" do
    sign_in_as @one
    @one.collection_items.delete_all
    get collection_export_path(format: :csv)

    assert_equal "set_abbrev,card_name,quantity,condition,language,card_id\n", response.body
  end

  test "without a session redirects to sign-in and sends no CSV (COL-11)" do
    get collection_export_path(format: :csv)

    assert_redirected_to new_session_path
    assert_no_match "Abactor", response.body
    assert_no_match "set_abbrev", response.body
  end

  test "the collection page links to the export" do
    sign_in_as @one
    get collection_path

    assert_select "a[href=?]", collection_export_path(format: :csv), "Exportar CSV"
  end
end
