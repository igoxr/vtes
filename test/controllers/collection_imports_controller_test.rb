require "test_helper"

class CollectionImportsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @one = users(:one)
    @two = users(:two)
    v5 = CardSet.create!(abbrev: "V5", vekn_id: 1, release_date: Date.new(2020, 11, 30))
    kot = CardSet.create!(abbrev: "KoT", vekn_id: 2, release_date: Date.new(2002, 1, 1))
    abactor = Card.create!(id: 100_001, kind: :library, name: "Abactor", card_type: "Action")
    anson_base = Card.create!(id: 200_001, kind: :crypt, name: "Anson", card_type: "Vampire", crypt_group: "3")
    anson_adv = Card.create!(id: 200_002, kind: :crypt, name: "Anson", card_type: "Vampire", crypt_group: "3", advanced: true)
    @abactor_v5 = Printing.create!(card: abactor, card_set: v5)
    Printing.create!(card: anson_base, card_set: kot)
    Printing.create!(card: anson_adv, card_set: kot)
    CollectionItem.create!(user: @one, printing: @abactor_v5, quantity: 7)
  end

  def csv_upload(name) = fixture_file_upload("collection_import/#{name}", "text/csv")

  def upload_csv(name)
    post collection_import_path, params: { file: csv_upload(name) }
  end

  def collection_of(user) = user.collection_items.pluck(:printing_id, :condition, :language, :quantity).sort

  test "no session: new, create and show redirect to sign-in and store nothing (COL-11)" do
    get new_collection_import_path
    assert_redirected_to new_session_path
    upload_csv "mixed.csv"
    assert_redirected_to new_session_path
    get collection_import_path
    assert_redirected_to new_session_path
    assert_equal 0, CollectionImport.count
  end

  test "new explains required columns, card_id and the accepted codes in pt-BR" do
    sign_in_as @one
    get new_collection_import_path

    assert_response :success
    assert_select "h1", "Importar coleção"
    assert_select "code", text: "set_abbrev,card_name,quantity,condition,language"
    assert_select "code", text: "card_id"
    assert_select "code", text: /near_mint, lightly_played/
    assert_select "code", text: /en, pt, es/
    assert_select "input[type=file][name=file]"
  end

  test "bad header: 422 with the pt-BR error, collection and staging unchanged (COL-08)" do
    sign_in_as @one
    assert_no_difference -> { CollectionImport.count } do
      upload_csv "bad_header.csv"
    end

    assert_response :unprocessable_content
    assert_select "li", text: "collection.csv: coluna obrigatória quantity ausente"
    assert_equal [ [ @abactor_v5.id, "", "", 7 ] ], collection_of(@one)
  end

  test "invalid UTF-8 and a missing file are rejected with 422 (COL-08)" do
    sign_in_as @one
    upload_csv "invalid_utf8.csv"
    assert_response :unprocessable_content
    assert_select "li", text: "collection.csv não está em UTF-8 válido"

    post collection_import_path
    assert_response :unprocessable_content
    assert_select "li", text: "selecione um arquivo CSV"
    assert_equal 0, CollectionImport.count
  end

  test "too many rows is rejected with 422 and nothing staged (COL-08)" do
    sign_in_as @one
    Tempfile.create([ "big", ".csv" ]) do |file|
      file.write("set_abbrev,card_name,quantity,condition,language\n" + ("V5,Abactor,1,,\n" * 10_001))
      file.flush
      post collection_import_path, params: { file: Rack::Test::UploadedFile.new(file.path, "text/csv") }
    end

    assert_response :unprocessable_content
    assert_select "li", text: "o arquivo excede o limite de 10.000 linhas de dados"
    assert_equal 0, CollectionImport.count
  end

  test "mixed file redirects to a preview with importable and rejected rows, collection unchanged (COL-07, COL-12)" do
    sign_in_as @one
    upload_csv "mixed.csv"
    assert_redirected_to collection_import_path
    follow_redirect!

    assert_response :success
    assert_select "h1", "Prévia da importação"
    assert_select "p", text: "3 linhas importáveis e 2 rejeitadas."
    assert_select "p", text: "Sua coleção atual tem 1 itens."
    assert_select "p strong", text: /substituída pelas linhas importáveis/
    assert_select "tbody tr", 5
    assert_match "impressão ambígua; informe o ID da carta", response.body
    assert_match "quantidade inválida", response.body
    assert_match "condição desconhecida", response.body
    assert_equal [ [ @abactor_v5.id, "", "", 7 ] ], collection_of(@one)
    assert_equal "pending", @one.reload.collection_import.status
  end

  test "status=rejected shows only rejected rows; status=valid only importable ones" do
    sign_in_as @one
    upload_csv "mixed.csv"

    get collection_import_path(status: "rejected")
    assert_select "tbody tr", 2
    assert_select "tbody tr td:nth-child(1)", text: "5"
    assert_no_match "Importável", response.body

    get collection_import_path(status: "valid")
    assert_select "tbody tr", 3
    assert_no_match "ambígua", response.body
  end

  test "preview paginates 100 rows per page" do
    sign_in_as @one
    Tempfile.create([ "many", ".csv" ]) do |file|
      file.write("set_abbrev,card_name,quantity,condition,language\n" + ("V5,Abactor,1,,\n" * 150))
      file.flush
      post collection_import_path, params: { file: Rack::Test::UploadedFile.new(file.path, "text/csv") }
    end

    get collection_import_path
    assert_select "tbody tr", 100
    get collection_import_path(page: 2)
    assert_select "tbody tr", 50
  end

  test "header-only file gives an empty preview warning that confirming empties the collection" do
    sign_in_as @one
    upload_csv "header_only.csv"
    follow_redirect!

    assert_response :success
    assert_select "tbody tr", 0
    assert_select "p", text: "0 linhas importáveis e 0 rejeitadas."
    assert_select "p", text: /confirmar esvazia a sua coleção/
    assert_equal 1, @one.collection_items.count
  end

  test "show without an import redirects to the collection with a notice" do
    sign_in_as @one
    get collection_import_path

    assert_redirected_to collection_path
    assert_equal "Não há importação em andamento.", flash[:notice]
  end

  test "user two never sees user one's preview" do
    sign_in_as @one
    upload_csv "mixed.csv"
    sign_out

    sign_in_as @two
    get collection_import_path
    assert_redirected_to collection_path
    assert_no_match "Abactor", response.body
  end

  test "the collection page links to the import" do
    sign_in_as @one
    get collection_path
    assert_select "a[href=?]", new_collection_import_path, "Importar CSV"
  end
end
