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

  # Simulates another tab cancelling the import between the controller lookup
  # and the locked re-read inside apply!.
  module CancelBeforeApply
    def apply!
      self.class.where(id:).delete_all if Thread.current[:cancel_before_apply]
      super
    end
  end
  CollectionImport.prepend(CancelBeforeApply)

  def confirm_import = post(confirm_collection_import_path)

  test "confirm replaces the collection with the valid rows, sums duplicates and shows the report (COL-13)" do
    sign_in_as @one
    CollectionItem.create!(user: @two, printing: @abactor_v5, quantity: 3, language: "pt")
    upload_csv "mixed.csv"
    confirm_import

    assert_redirected_to collection_import_path
    kot_adv = Printing.joins(:card).find_by!(cards: { id: 200_002 })
    assert_equal [ [ @abactor_v5.id, "near_mint", "en", 5 ], [ kot_adv.id, "", "", 1 ] ].sort, collection_of(@one)
    assert_equal [ [ @abactor_v5.id, "", "pt", 3 ] ], collection_of(@two)

    follow_redirect!
    assert_select "h1", "Relatório da importação"
    assert_select "p", text: "3 linhas aplicadas e 2 rejeitadas."
    assert_select "tbody tr", 2
    assert_select "a[href=?]", collection_import_path(format: :csv)
    assert_match "impressão ambígua", response.body
  end

  test "GET import.csv returns the rejected rows after applying (COL-13)" do
    sign_in_as @one
    upload_csv "mixed.csv"
    confirm_import
    get collection_import_path(format: :csv)

    assert_response :success
    assert_equal "text/csv; charset=utf-8", response.content_type
    assert_match(/attachment; filename="collection-rejected-\d{4}-\d{2}-\d{2}\.csv"/, response.headers["Content-Disposition"])
    lines = response.body.lines(chomp: true)
    assert_equal "line,set_abbrev,card_name,quantity,condition,language,card_id,errors", lines.first
    assert_equal 3, lines.size
    assert_match(/\A5,KoT,Anson,1,,,,printing_ambiguous\z/, lines[1])
    assert_match(/\A6,V5,"Abactor, again",abc,bad,,,quantity_invalid condition_invalid printing_not_found\z/, lines[2])
  end

  test "confirming twice applies once" do
    sign_in_as @one
    upload_csv "mixed.csv"
    confirm_import
    after_first = collection_of(@one)
    confirm_import

    assert_redirected_to collection_path
    assert_equal "Não há importação pendente para confirmar.", flash[:notice]
    assert_equal after_first, collection_of(@one)
  end

  test "stale preview: message, collection unchanged and the upload form again" do
    sign_in_as @one
    upload_csv "mixed.csv"
    @one.collection_import.rows.where(error_keys: "").first.update_columns(printing_id: nil)
    confirm_import

    assert_redirected_to new_collection_import_path
    assert_equal "Uma impressão do arquivo deixou de existir no catálogo. Envie o arquivo novamente.", flash[:alert]
    assert_equal [ [ @abactor_v5.id, "", "", 7 ] ], collection_of(@one)
    assert_equal "pending", @one.collection_import.status
  end

  test "confirm cancelled by another tab in the meantime redirects with a notice and changes nothing" do
    sign_in_as @one
    upload_csv "mixed.csv"
    Thread.current[:cancel_before_apply] = true
    confirm_import

    assert_redirected_to collection_path
    assert_equal "Não há importação pendente para confirmar.", flash[:notice]
    assert_equal [ [ @abactor_v5.id, "", "", 7 ] ], collection_of(@one)
  ensure
    Thread.current[:cancel_before_apply] = nil
  end

  test "cancel removes the import and leaves the collection identical (COL-12)" do
    sign_in_as @one
    upload_csv "mixed.csv"
    delete collection_import_path

    assert_redirected_to collection_path
    assert_equal "Importação cancelada; sua coleção não foi alterada.", flash[:notice]
    assert_equal 0, CollectionImport.count
    assert_equal 0, CollectionImportRow.count
    assert_equal [ [ @abactor_v5.id, "", "", 7 ] ], collection_of(@one)
  end

  test "confirm or cancel without a pending import redirects with a notice and changes nothing" do
    sign_in_as @one
    confirm_import
    assert_redirected_to collection_path
    assert_equal "Não há importação pendente para confirmar.", flash[:notice]

    delete collection_import_path
    assert_redirected_to collection_path
    assert_equal "Não há importação pendente para cancelar.", flash[:notice]
    assert_equal [ [ @abactor_v5.id, "", "", 7 ] ], collection_of(@one)
  end

  test "cancel does not discard an applied report" do
    sign_in_as @one
    upload_csv "mixed.csv"
    confirm_import
    delete collection_import_path

    assert_equal "Não há importação pendente para cancelar.", flash[:notice]
    assert_equal "applied", @one.reload.collection_import.status
  end

  test "the preview offers confirm and cancel buttons" do
    sign_in_as @one
    upload_csv "mixed.csv"
    get collection_import_path

    assert_select "form[action=?] button", confirm_collection_import_path, "Confirmar importação"
    assert_select "form[action=?] button", collection_import_path, "Cancelar importação"
  end

  test "no session: confirm, destroy and the CSV report redirect to sign-in" do
    post confirm_collection_import_path
    assert_redirected_to new_session_path
    delete collection_import_path
    assert_redirected_to new_session_path
    get collection_import_path(format: :csv)
    assert_redirected_to new_session_path
    assert_no_match "line,set_abbrev", response.body.to_s
  end

  test "confirm and cancel act only on the signed-in user's import, never another user's (COL-05)" do
    sign_in_as @one
    upload_csv "mixed.csv"
    before_one = collection_of(@one)

    sign_in_as @two
    confirm_import
    assert_redirected_to collection_path
    assert_equal "Não há importação pendente para confirmar.", flash[:notice]
    delete collection_import_path
    assert_redirected_to collection_path

    assert_equal "pending", @one.reload.collection_import.status
    assert_equal before_one, collection_of(@one)
    assert_equal [], collection_of(@two)

    upload_csv "mixed.csv" # still signed in as @two
    sign_in_as @one
    delete collection_import_path
    assert_nil @one.reload.collection_import
    assert_equal "pending", @two.reload.collection_import.status

    upload_csv "mixed.csv" # signed in as @one again
    sign_in_as @two
    confirm_import
    assert_equal "applied", @two.reload.collection_import.status
    assert_equal "pending", @one.reload.collection_import.status
    assert_equal before_one, collection_of(@one)
  end
  # Per-user isolation of confirm/cancel (COL-05; hardening G3)

  Upload = Struct.new(:bytes) do
    def size = bytes.bytesize
    def read = bytes.dup
  end

  def stage_for(user, body = "V5,Abactor,2,,,\n")
    result = Collection::CsvImport.call(Upload.new("set_abbrev,card_name,quantity,condition,language,card_id\n#{body}".b))
    CollectionImport.stage!(user, result, filename: "#{user.username}.csv")
  end

  test "another user without an import cannot confirm or cancel someone else's pending import" do
    import = stage_for(@one)
    before = collection_of(@one)
    sign_in_as @two

    confirm_import
    assert_redirected_to collection_path
    assert_equal "Não há importação pendente para confirmar.", flash[:notice]

    delete collection_import_path
    assert_redirected_to collection_path
    assert_equal "Não há importação pendente para cancelar.", flash[:notice]

    assert import.reload.pending?
    assert_equal before, collection_of(@one)
  end

  test "with two pending imports, confirm and cancel only act on the signed-in user's own" do
    mine = stage_for(@one, "V5,Abactor,5,,,\n")
    theirs = stage_for(@two, "V5,Abactor,9,,,\n")
    sign_in_as @two

    confirm_import
    assert theirs.reload.applied?
    assert mine.reload.pending?
    assert_equal [ [ @abactor_v5.id, "", "", 7 ] ], collection_of(@one)
    assert_equal [ [ @abactor_v5.id, "", "", 9 ] ], collection_of(@two)

    other = stage_for(@two, "V5,Abactor,1,,,\n")
    delete collection_import_path
    assert_not CollectionImport.exists?(other.id)
    assert mine.reload.pending?
    assert_equal [ [ @abactor_v5.id, "", "", 7 ] ], collection_of(@one)
  end

  test "LAY-31 the import page keeps the title, the CSV instructions, the contract, the file field and both actions" do
    sign_in_as @one

    get new_collection_import_path

    assert_select "h1", "Importar coleção"
    assert_select ".card p", "Envie um arquivo CSV em UTF-8 com uma linha por item da coleção."
    assert_select ".card li", "Colunas obrigatórias: set_abbrev,card_name,quantity,condition,language"
    assert_select ".card li", /Coluna opcional.*card_id/m
    assert_select ".card li", /Condições aceitas.*near_mint, lightly_played, moderately_played, heavily_played, damaged/m
    assert_select ".card li", /Idiomas aceitos.*en, pt, es, fr, de, it/m
    assert_select ".card li", "Limites: 5 MiB e 10000 linhas de dados."
    assert_select ".card p strong", "Ao confirmar, a importação substitui toda a sua coleção atual pelas linhas válidas do arquivo."
    assert_select ".card label", "Arquivo CSV"
    assert_select ".card input[type=file][name=file]"
    assert_select ".card button[type=submit]", "Enviar e ver prévia"
    assert_select ".card a[href=?]", collection_path, "Voltar à coleção"
  end

  test "LAY-32 the preview shows file, counts, warning, filters, columns, actions and pagination" do
    sign_in_as @one
    upload_csv "mixed.csv"

    stub_const(CollectionImportsController, :PER_PAGE, 1) { get collection_import_path }

    assert_select ".collection-import-summary p", "Arquivo: mixed.csv"
    assert_select ".collection-import-summary p", /\d+ linhas importáveis e \d+ rejeitadas\./
    assert_select ".collection-import-summary p", "Sua coleção atual tem 1 itens."
    assert_select ".collection-import-summary p strong", /sua coleção atual será substituída/
    assert_equal [ "Todas", "Importáveis", "Rejeitadas" ], css_select(".nav-tabs a.nav-link").map { _1.text.strip }
    assert_equal [ "Linha", "Expansão", "Carta", "Quantidade", "Condição", "Idioma", "ID da carta", "Resultado" ], css_select("thead th").map { _1.text.strip }
    assert_select ".collection-import-summary button", "Confirmar importação"
    assert_select ".collection-import-summary button", "Cancelar importação"
    assert_select "ul.pagination a.page-link", "Próxima"
  end

  test "LAY-32 an applied import shows the report with counts and the download of the rejected rows" do
    sign_in_as @one
    upload_csv "mixed.csv"
    post confirm_collection_import_path

    get collection_import_path

    assert_select "h1", "Relatório da importação"
    assert_select ".collection-import-summary p", /\d+ .*rejeitadas/
    assert_select ".collection-import-summary a[href=?]", collection_import_path(format: :csv)
    assert_select "button", { text: "Confirmar importação", count: 0 }
  end
end
