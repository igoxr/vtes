require "test_helper"

class DeckImportsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @one = users(:one)
    @two = users(:two)
    @deck = Deck.create!(user: @one, name: "My Deck")
    @gustaphe = Card.create!(id: 200_001, kind: :crypt, name: "Gustaphe Brunnelle", card_type: "Vampire", crypt_group: "2")
    @alan = Card.create!(id: 200_002, kind: :crypt, name: "Alan Sovereign", card_type: "Vampire", crypt_group: "3")
    @alan_adv = Card.create!(id: 200_003, kind: :crypt, name: "Alan Sovereign", card_type: "Vampire", crypt_group: "3", advanced: true)
    @blood_doll = Card.create!(id: 100_001, kind: :library, name: "Blood Doll", card_type: "Master")
    Card.update_all("name_search = unaccent(name)")
    @deck.deck_cards.create!(card: @blood_doll, quantity: 7)
  end

  def deck_lines
    @deck.deck_cards.order(:card_id).pluck(:card_id, :quantity)
  end

  def cells(selector)
    css_select(selector).map { _1.text.strip }
  end

  def preview(text, deck: @deck, **params)
    post deck_import_path(deck), params: { text:, **params }
  end

  test "the deck page links to the import form, which explains the format" do
    sign_in_as @one
    get deck_path(@deck)
    assert_select "a[href=?]", new_deck_import_path(@deck), "Importar texto"

    get new_deck_import_path(@deck)
    assert_response :success
    assert_select "h1", "Importar texto em My Deck"
    assert_select "textarea[name=text]"
    assert_select "li", /Limites: 64 KiB e 2000 linhas/
    assert_select "strong", "A importação substitui todo o conteúdo do deck depois da confirmação."
  end

  test "valid text shows a preview of each card by section and writes nothing (DECK-13)" do
    sign_in_as @one
    text = "Deck Name: Other\nCrypt (12 cards)\n12x Gustaphe Brunnelle   5 OBF\nLibrary (60 cards)\nMaster (60)\n60x Blood Doll\n"

    assert_no_changes -> { deck_lines } do
      preview(text)
    end

    assert_response :success
    assert_select "h1", "Prévia da importação em My Deck"
    assert_equal [ "3", "12", "12x Gustaphe Brunnelle   5 OBF", "Gustaphe Brunnelle (G2)" ], cells("#import-crypt #import-line-3 td")
    assert_equal [ "6", "60", "60x Blood Doll", "Blood Doll" ], cells("#import-library #import-line-6 td")
    assert_select "p", "Resultado: cripta com 12 cartas e biblioteca com 60 cartas."
    assert_select "p", "Deck legal"
    assert_select "strong", "Ao confirmar, a importação substitui o conteúdo do deck pelas cartas abaixo."
    assert_equal text, css_select("input[type=hidden][name=text]").sole["value"]
    assert_select "form[data-turbo=false]"
  end

  test "an ambiguous line shows section, line, text and one option per candidate (DECK-14)" do
    sign_in_as @one
    preview("Crypt\n2x Alan Sovereign\nLibrary\n")

    assert_response :success
    assert_select "#import-crypt #import-line-2" do
      assert_select "td", "2"
      assert_select "td", "2x Alan Sovereign"
      assert_select "select[name=?] option", "resolutions[2]", 3
      assert_select "option[value=?]", @alan.id.to_s, "Alan Sovereign (G3)"
      assert_select "option[value=?]", @alan_adv.id.to_s, "Alan Sovereign (G3 ADV)"
      assert_select "span", "nome ambíguo; escolha a carta"
    end
    assert_select "strong", "Corrija ou resolva as linhas com erro antes de confirmar."
  end

  test "a chosen candidate is kept selected in the refreshed preview (DECK-14)" do
    sign_in_as @one
    preview("Crypt\n2x Alan Sovereign\nLibrary\n", resolutions: { "2" => @alan_adv.id })

    assert_select "option[selected][value=?]", @alan_adv.id.to_s
    assert_select "#import-line-2 span", "Alan Sovereign (G3 ADV)"
    assert_select "strong", { text: "Corrija ou resolva as linhas com erro antes de confirmar.", count: 0 }
  end

  test "an unknown card and an unparseable line are shown as errors (DECK-14)" do
    sign_in_as @one
    preview("Crypt\nLibrary\n3x No Such Card\n419 Operation\n")

    assert_response :success
    assert_select "#import-library #import-line-3 span", "carta não encontrada nesta seção"
    assert_select "#import-library #import-line-4 span", "linha não reconhecida; use o formato \"2x Nome da carta\""
  end

  test "pasted text is escaped in the preview" do
    sign_in_as @one
    preview("Crypt\nLibrary\n1x <script>alert(1)</script>\n")

    assert_response :success
    assert_no_match "<script>alert(1)</script>", response.body
    assert_includes response.body, "&lt;script&gt;alert(1)&lt;/script&gt;"
  end

  test "structural errors re-render the form with 422 and keep the deck (DECK-15)" do
    sign_in_as @one
    cases = {
      "" => "Cole o texto do deck.",
      ("1x Blood Doll\n" * 5_000) => "O texto passa do limite de 64 KiB.",
      "Deck Name: X\n1x Blood Doll\n" => "Há linha de carta antes do primeiro cabeçalho Crypt ou Library.",
      "Crypt\n1x Gustaphe Brunnelle\n" => "O texto precisa dos cabeçalhos Crypt e Library; uma seção vazia é só o cabeçalho, sem linhas."
    }

    cases.each do |text, message|
      assert_no_changes -> { deck_lines } do
        preview(text)
      end
      assert_response :unprocessable_content
      assert_select "ul li", message
      assert_select "textarea[name=text]"
    end

    post deck_import_path(@deck)
    assert_response :unprocessable_content
    assert_select "ul li", "Cole o texto do deck."
  end

  test "another user gets 404 on the form and the preview, private or public (DECK-06)" do
    sign_in_as @two

    [ false, true ].each do |public|
      @deck.update!(public:)
      get new_deck_import_path(@deck)
      assert_response :not_found

      preview("Crypt\nLibrary\n1x Blood Doll\n")
      assert_response :not_found
    end
    assert_equal [ [ @blood_doll.id, 7 ] ], deck_lines
  end

  test "without a session it redirects to sign-in (DECK-05)" do
    get new_deck_import_path(@deck)
    assert_redirected_to new_session_path

    preview("Crypt\nLibrary\n1x Blood Doll\n")
    assert_redirected_to new_session_path
  end
end
