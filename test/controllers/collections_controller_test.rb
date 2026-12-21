require "test_helper"

class CollectionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @one = users(:one)
    @two = users(:two)
    @v5 = CardSet.create!(abbrev: "V5", vekn_id: 1, release_date: Date.new(2020, 11, 30))
    @kot = CardSet.create!(abbrev: "KoT", vekn_id: 2, release_date: Date.new(2002, 1, 1))
    @abactor = Card.create!(id: 100_001, kind: :library, name: "Abactor", card_type: "Action")
    @anson_base = Card.create!(id: 200_001, kind: :crypt, name: "Anson", card_type: "Vampire", crypt_group: "3")
    @anson_adv = Card.create!(id: 200_002, kind: :crypt, name: "Anson", card_type: "Vampire", crypt_group: "3", advanced: true)
  end

  def printing(card, set) = Printing.find_or_create_by!(card: card, card_set: set)

  test "requires a session (COL-05)" do
    get collection_path
    assert_redirected_to new_session_path
  end

  test "lists only the signed-in user's items with card, set, quantity, condition and language (COL-03)" do
    CollectionItem.create!(user: @one, printing: printing(@abactor, @v5), quantity: 3, condition: "near_mint", language: "pt")
    CollectionItem.create!(user: @two, printing: printing(@anson_base, @kot), quantity: 7, condition: "damaged", language: "fr")
    sign_in_as @one

    get collection_path

    assert_response :success
    assert_select "h1", "Minha coleção"
    assert_select ".collection-item", 1
    assert_select ".collection-item-name a[href=?]", card_path(@abactor), "Abactor"
    assert_select ".collection-item-set", "V5"
    assert_select ".collection-item-quantity", "3"
    assert_select ".collection-item-condition", "Praticamente nova"
    assert_select ".collection-item-language", "Português"
    assert_no_match "Anson", response.body
    assert_no_match "Danificada", response.body
  end

  test "the other user sees only theirs" do
    CollectionItem.create!(user: @one, printing: printing(@abactor, @v5), quantity: 3)
    CollectionItem.create!(user: @two, printing: printing(@anson_base, @kot), quantity: 7, condition: "damaged", language: "fr")
    sign_in_as @two

    get collection_path

    assert_select ".collection-item", 1
    assert_select ".collection-item-quantity", "7"
    assert_no_match "Abactor", response.body
  end

  test "an empty collection shows the pt-BR empty state with links to the catalog and the import" do
    sign_in_as @one

    get collection_path

    assert_response :success
    assert_select "table", 0
    assert_select "h2", "Sua coleção está vazia"
    assert_select "a[href=?]", "/cards"
    assert_select "a[href=?]", "/collection/import/new"
  end

  test "LAY-10 the header shows the title, the total, the description and both CSV actions even when empty" do
    sign_in_as @one

    get collection_path

    assert_select "h1", "Minha coleção"
    assert_select ".collection-total", "0 cartas"
    assert_select "p", "Gerencie suas cópias físicas, edições e disponibilidade para montagem de decks."
    assert_select "a[href=?]", new_collection_import_path, "Importar CSV"
    assert_select "a[href=?]", collection_export_path(format: :csv), "Exportar CSV"
    assert_select ".collection-kpi", 0
  end

  test "LAY-11 the empty block has the capture's title, text and two actions" do
    sign_in_as @one

    get collection_path

    assert_select ".collection-empty h2", "Sua coleção está vazia"
    assert_select ".collection-empty p", "Você ainda não registrou nenhuma carta no seu inventário. Adicione impressões diretamente pelo catálogo de cartas ou importe sua planilha em formato CSV."
    assert_select ".collection-empty a.btn[href=?]", cards_path, "Explorar catálogo de cartas"
    assert_select ".collection-empty a.btn[href=?]", new_collection_import_path, "Importar arquivo CSV"
  end

  test "LAY-28 the empty state imports through the real flow and claims no VDB or LackeyCCG compatibility" do
    sign_in_as @one

    get collection_path
    assert_select ".collection-empty a[href=?]", new_collection_import_path, "Importar arquivo CSV"
    assert_no_match(/VDB|LackeyCCG/i, response.body)

    get new_collection_import_path
    assert_select "input[type=file]"
  end

  test "LAY-40 the figures cover the whole collection, not the current page" do
    CollectionItem.create!(user: @one, printing: printing(@anson_base, @v5), quantity: 3)
    CollectionItem.create!(user: @one, printing: printing(@abactor, @kot), quantity: 15)
    sign_in_as @one

    stub_const(CollectionsController, :PER_PAGE, 1) { get collection_path(page: 2) }

    assert_select ".collection-total", "18 cartas"
    assert_equal [ "Total de Cópias", "Cripta / Biblioteca", "Edições" ], css_select(".collection-kpi dt").map { _1.text.strip }
    assert_equal [ "18 cartas 2 únicas", "3 · 15 17% / 83%", "2 edições KoT · V5" ], css_select(".collection-kpi dd").map { _1.text.squish }
  end

  test "base and advanced printings of a same-set homonym pair show distinct markers" do
    CollectionItem.create!(user: @one, printing: printing(@anson_base, @kot), quantity: 1)
    CollectionItem.create!(user: @one, printing: printing(@anson_adv, @kot), quantity: 2)
    sign_in_as @one

    get collection_path

    assert_select ".collection-item", 2
    assert_select ".collection-items > li:nth-child(1) .collection-item-name", /\(Grupo 3\)/
    assert_select ".collection-items > li:nth-child(1) .collection-item-name", { text: /Avançada/, count: 0 }
    assert_select ".collection-items > li:nth-child(2) .collection-item-name", /\(Grupo 3, Avançada\)/
  end

  test "empty condition and language show the not informed label" do
    CollectionItem.create!(user: @one, printing: printing(@abactor, @v5), quantity: 1)
    sign_in_as @one

    get collection_path

    assert_select ".collection-item-condition", "Não informado"
    assert_select ".collection-item-language", "Não informado"
  end

  test "orders by card name, set release date, condition and language" do
    CollectionItem.create!(user: @one, printing: printing(@anson_base, @v5), quantity: 1, condition: "near_mint")
    CollectionItem.create!(user: @one, printing: printing(@anson_base, @kot), quantity: 2, condition: "damaged")
    CollectionItem.create!(user: @one, printing: printing(@abactor, @v5), quantity: 3)
    CollectionItem.create!(user: @one, printing: printing(@abactor, @kot), quantity: 4, condition: "near_mint", language: "pt")
    CollectionItem.create!(user: @one, printing: printing(@abactor, @kot), quantity: 5, condition: "near_mint", language: "en")
    sign_in_as @one

    get collection_path

    assert_equal %w[5 4 3 2 1], css_select(".collection-item-quantity").map { _1.text.strip }
  end

  test "paginates at 50 per page" do
    (1..51).each do |i|
      card = Card.create!(id: 300_000 + i, kind: :library, name: format("Card %02d", i), card_type: "Master")
      CollectionItem.create!(user: @one, printing: printing(card, @v5), quantity: 1)
    end
    sign_in_as @one

    get collection_path
    assert_select ".collection-item", 50
    assert_no_match "Card 51", response.body
    assert_select "a[href=?]", collection_path(page: 2), "Próxima"

    get collection_path(page: 2)
    assert_select ".collection-item", 1
    assert_select ".collection-item-name a", "Card 51"
    assert_select "a[href=?]", collection_path(page: 1), "Anterior"
  end

  test "a page past the last offers a link to the last page" do
    CollectionItem.create!(user: @one, printing: printing(@abactor, @v5), quantity: 1)
    sign_in_as @one

    get collection_path(page: 9)

    assert_response :success
    assert_select "table", 0
    assert_select "a[href=?]", collection_path(page: 1), "Ir para a última página"
  end

  test "layout shows the collection link only with a session" do
    get cards_path
    assert_select "nav a[href=?]", collection_path, 0

    sign_in_as @one
    get cards_path
    assert_select "nav a[href=?]", collection_path, "Minha coleção"
    assert_select "#sidebar [aria-labelledby=sidebar-inventory] a[href=?]", collection_path, "Minha coleção"
    assert_select "body > nav #account-menu a.dropdown-item[href=?]", collection_path, "Minha coleção"
  end

  test "LAY-27 each item is a card with card, set, quantity, condition, language, group, advanced and actions" do
    item = CollectionItem.create!(user: @one, printing: printing(@anson_adv, @kot), quantity: 2, condition: "near_mint", language: "pt")
    sign_in_as @one

    get collection_path

    assert_select "ul.collection-items.row-cols-1.row-cols-lg-2 > li", 1
    assert_select ".collection-item .collection-item-name", /Anson\s+\(Grupo 3, Avançada\)/
    assert_select ".collection-item .visually-hidden", "Expansão:"
    assert_select ".collection-stepper[aria-label=?]", "Quantidade de Anson"
    assert_equal [ "Condição:", "Idioma:" ], css_select(".collection-item dt").map { _1.text.strip }
    assert_equal [ "Praticamente nova", "Português" ], css_select(".collection-item dd").map { _1.text.strip }
    assert_equal [ "KoT", "2" ], %w[set quantity].map { css_select(".collection-item-#{_1}").text.strip }
    assert_select ".collection-item-category", "Cripta · Vampire"
    assert_select ".collection-item-actions a[href=?]", edit_collection_item_path(item), "Editar"
    assert_select ".collection-item-actions form[action=?][data-turbo-confirm=?] button", collection_item_path(item), "Remover este item da coleção?", /Remover/
  end

  test "LAY-27 the list shows the total, the page and both directions of the pagination" do
    CollectionItem.create!(user: @one, printing: printing(@abactor, @v5), quantity: 1)
    CollectionItem.create!(user: @one, printing: printing(@abactor, @kot), quantity: 1)
    CollectionItem.create!(user: @one, printing: printing(@anson_base, @v5), quantity: 1)
    sign_in_as @one

    stub_const(CollectionsController, :PER_PAGE, 1) { get collection_path(page: 2) }

    assert_select "p", "3 itens na coleção (Página 2 de 3)"
    assert_select "a[href=?]", collection_path(page: 1), "Anterior"
    assert_select "a[href=?]", collection_path(page: 3), "Próxima"
  end

  test "LAY-13 import, export, edit and remove keep their destinations and the removal confirmation" do
    item = CollectionItem.create!(user: @one, printing: printing(@abactor, @v5), quantity: 1)
    sign_in_as @one

    get collection_path

    assert_select "a[href=?]", new_collection_import_path, "Importar CSV"
    assert_select "a[href=?]", collection_export_path(format: :csv), "Exportar CSV"
    assert_select "a[href=?]", edit_collection_item_path(item), "Editar"
    assert_select "form[action=?][data-turbo-confirm=?] input[name=_method][value=delete]", collection_item_path(item), "Remover este item da coleção?"
  end

  test "LAY-27 the set chip names the set in full when the catalog has its name" do
    @kot.update!(full_name: "Keepers of Tradition")
    CollectionItem.create!(user: @one, printing: printing(@abactor, @kot), quantity: 1)
    sign_in_as @one

    get collection_path

    assert_select ".collection-item-set", "Keepers of Tradition (KoT)"
    assert_select ".collection-item-category", "Biblioteca · Action"
  end

  test "LAY-11 the empty state keeps both actions non-primary under its emblem (DSY-16)" do
    sign_in_as @one

    get collection_path

    assert_select "main .btn-primary", 0
    assert_select ".collection-emblem[aria-hidden=true] svg"
    assert_select "a.btn.btn-secondary[href=?]", cards_path, "Explorar catálogo de cartas"
  end
end
