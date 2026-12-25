require "test_helper"

class DeckSuggestionsControllerTest < ActionDispatch::IntegrationTest
  include ProductionErrorPagesHelper

  setup do
    @one = users(:one)
    @two = users(:two)
    @deck = Deck.create!(user: @one, name: "Deck A")
    @event = Twda::Event.create!(identity_key: "e", name: "Evento", date: "2022-05-01")
    @seed = library(100_001, "Seed One")
    @abactor = library(100_002, "Abactor")
    @ezra = crypt(200_002, "Ezra")
    @deck.deck_cards.create!(card: @seed, quantity: 2)

    # d1 and d2 hold the seed; Abactor in both, Ezra in d2 only.
    twda("d1", [ @seed, 1 ], [ @abactor, 2 ])
    twda("d2", [ @seed, 1 ], [ @abactor, 1 ], [ @ezra, 1 ])
    twda("d3", [ @seed, 1 ])
  end

  def library(id, name)
    Card.create!(id:, kind: :library, name:, card_type: "Master")
  end

  def crypt(id, name)
    Card.create!(id:, kind: :crypt, name:, card_type: "Vampire", crypt_group: "3")
  end

  def twda(external_id, *lines)
    deck = Twda::Deck.create!(external_id:, event: @event, name: "TWDA #{external_id}")
    lines.each_with_index do |(card, count), position|
      deck.deck_cards.create!(card:, external_card_id: card.id, kind: card.kind, count:, position:, printed_name: card.name)
    end
  end

  def own(card, quantity)
    set = CardSet.find_or_create_by!(abbrev: "Jyhad", vekn_id: 1, release_date: Date.new(1994, 8, 16))
    CollectionItem.create!(user: @one, printing: Printing.find_or_create_by!(card:, card_set: set), quantity:)
  end

  def names
    css_select("tbody tr td:first-child a").map(&:text)
  end

  test "the owner gets the panel inside the deck_suggestions frame (SUG-11)" do
    sign_in_as @one

    get deck_suggestions_path(@deck)

    assert_response :success
    assert_select "turbo-frame#deck_suggestions h2", "Sugestões da TWDA"
  end

  test "another user's deck, private or public, and a missing id are 404; a visitor goes to login (SUG-11)" do
    [ false, true ].each do |visibility|
      deck = Deck.create!(user: @one, name: "Theirs #{visibility}", public: visibility)
      deck.deck_cards.create!(card: @seed, quantity: 1)
      sign_in_as @two
      with_production_error_pages do
        get deck_suggestions_path(deck)
        assert_response :not_found
      end
    end
    with_production_error_pages do
      get deck_suggestions_path(0)
      assert_response :not_found
    end

    delete session_path
    get deck_suggestions_path(@deck)
    assert_redirected_to new_session_path
  end

  test "lists candidates with support, frequency and the best seed pair in the PORO order (SUG-03, SUG-04)" do
    @one.update!(prioritize_style: false)
    sign_in_as @one

    get deck_suggestions_path(@deck)

    assert_equal [ "Abactor", "Ezra" ], names
    rows = css_select("tbody tr").map { |tr| tr.css("td").map { _1.text.strip } }
    assert_equal [ "Abactor", "Biblioteca", "2", "66,7%", "Seed One: 2 de 3 decks" ], rows.first
    assert_equal [ "Ezra", "Cripta", "1", "33,3%", "Seed One: 1 de 3 decks" ], rows.last
    assert_match "3 decks da TWDA", css_select("turbo-frame p").map(&:text).join
  end

  test "a candidate that is itself the only seed has no pair to show (SUG-04)" do
    @one.update!(prioritize_style: false)
    sign_in_as @one

    get deck_suggestions_path(@deck, exclude_present: "0")

    row = css_select("tbody tr").find { _1.at_css("td a").text == "Seed One" }
    assert_equal [ "Seed One", "Biblioteca", "3", "100,0%", "" ], row.css("td").map { _1.text.strip }
  end

  test "form parameters reach the PORO and the controls reflect them (SUG-05, SUG-06, SUG-07)" do
    sign_in_as @one

    get deck_suggestions_path(@deck, section: "crypt", exclude_present: "0", legal_groups: "1")

    assert_equal [ "Ezra" ], names
    assert_select "select[name=section] option[selected][value=crypt]"
    assert_select "input[type=checkbox][name=exclude_present]:not([checked])"
    assert_select "input[type=checkbox][name=legal_groups][checked]"
    assert_select "input[type=checkbox][name=owned]:not([checked])"
    assert_select "input[type=hidden][name=exclude_present][value='0']"
  end

  test "the legal groups filter starts checked and the illegal crypt notice shows only when it hides the crypt (USA-05, USA-07)" do
    notice = "A cripta do deck já combina grupos ilegais; nenhuma carta de cripta com grupo passa neste filtro. Desmarque-o para ver todas."
    deck = Deck.create!(user: @one, name: "Illegal")
    deck.deck_cards.create!(card: @seed, quantity: 1)
    sign_in_as @one

    get deck_suggestions_path(deck)
    assert_select "input[type=checkbox][name=legal_groups][checked]"
    assert_select "turbo-frame p", text: notice, count: 0

    [ "1", "3" ].each_with_index do |group, i|
      card = Card.create!(id: 200_050 + i, kind: :crypt, name: "Cripta G#{group}", card_type: "Vampire", crypt_group: group)
      deck.deck_cards.create!(card:, quantity: 1)
    end
    [ {}, { section: "all" }, { section: "crypt" } ].each do |params|
      get deck_suggestions_path(deck, params)
      assert_select "turbo-frame p", text: notice, count: 1
    end
    [ { section: "library" }, { legal_groups: "0" } ].each do |params|
      get deck_suggestions_path(deck, params)
      assert_select "turbo-frame p", text: notice, count: 0
    end
  end

  test "an invalid value falls back to the default (SUG-05)" do
    @one.update!(prioritize_style: false)
    sign_in_as @one

    get deck_suggestions_path(@deck, section: "bogus", owned: "x")

    assert_equal [ "Abactor", "Ezra" ], names
    assert_select "select[name=section] option[selected][value=all]"
    assert_select "input[type=checkbox][name=exclude_present][checked]"
  end

  test "ownership shows only with owned=1 and never for a candidate with no copies (SUG-08)" do
    own(@abactor, 3)
    sign_in_as @one

    get deck_suggestions_path(@deck)
    assert_select "th", text: "Coleção", count: 0
    assert_no_match "Possui", response.body

    get deck_suggestions_path(@deck, owned: "1")
    assert_select "th", text: "Coleção"
    assert_equal "Possui 3 cópias", css_select("tbody tr").find { _1.at_css("td a").text == "Abactor" }.css("td").last.text.strip
    assert_equal "", css_select("tbody tr").find { _1.at_css("td a").text == "Ezra" }.css("td").last.text.strip
  end

  test "the owned filter starts unchecked and independent from the highlight, and shows the Coleção column (USA-11, USA-53, SUG-08)" do
    own(@abactor, 3)
    sign_in_as @one

    get deck_suggestions_path(@deck)
    assert_select "input[type=checkbox][name=only_owned]:not([checked])"
    assert_select "input[type=hidden][name=only_owned][value='0']"
    assert_select "label[for=only_owned]", "Somente cartas que tenho"
    assert_select "label[for=owned]", "Destacar cartas da minha coleção"

    get deck_suggestions_path(@deck, owned: "1")
    assert_equal [ "Abactor", "Ezra" ], names
    assert_select "input[type=checkbox][name=only_owned]:not([checked])"

    get deck_suggestions_path(@deck, only_owned: "1", owned: "0")
    assert_equal [ "Abactor" ], names
    assert_select "input[type=checkbox][name=only_owned][checked]"
    assert_select "input[type=checkbox][name=owned]:not([checked])"
    assert_select "th", text: "Coleção"
    assert_equal "Possui 3 cópias", css_select("tbody tr td").last.text.strip
  end

  test "a deck without cards shows the pt-BR empty state asking for cards (SUG-09)" do
    empty = Deck.create!(user: @one, name: "Empty")
    sign_in_as @one

    get deck_suggestions_path(empty)

    assert_response :success
    assert_match "Adicione cartas ao deck", response.body
    assert_select "table", 0
    assert_select "main form", 0
  end

  test "seeds that appear in no TWDA deck show the no-suggestions state (SUG-09)" do
    other = Deck.create!(user: @one, name: "Other")
    other.deck_cards.create!(card: library(100_009, "Lonely"), quantity: 1)
    sign_in_as @one

    get deck_suggestions_path(other)

    assert_match "Nenhuma sugestão", response.body
    assert_select "table", 0
  end

  test "candidate links break out of the frame to the card page (SUG-10)" do
    sign_in_as @one

    get deck_suggestions_path(@deck)

    assert_select "tbody a[href=?][data-turbo-frame=_top]", card_path(@abactor), text: "Abactor"
  end

  test "paginates keeping the criteria; a page past the end offers the last page" do
    @one.update!(prioritize_style: false)
    extra = (1..55).map { library(101_000 + _1, "Extra %02d" % _1) }
    twda("big", [ @seed, 1 ], *extra.map { [ _1, 1 ] })
    sign_in_as @one

    get deck_suggestions_path(@deck, section: "library", owned: "1")
    assert_select "tbody tr", 50
    assert_select "nav a[href=?]", deck_suggestions_path(@deck, section: "library", exclude_present: "1", legal_groups: "1", owned: "1", only_owned: "0", page: 2), text: "Próxima"
    assert_select "nav a", text: "Anterior", count: 0

    @one.update!(prioritize_style: true)
    get deck_suggestions_path(@deck, page: 9)
    assert_select "tbody tr", 0
    assert_select "a", text: "Ir para a última página"
    assert_select "nav a", text: "Anterior", count: 0 # past the end there is no "previous" either (G-05)
  end

  test "card and seed names are escaped, never rendered as markup (G-04)" do
    @one.update!(prioritize_style: false)
    seed = library(100_900, "<i>seed</i>")
    candidate = library(100_901, "<b>x</b>")
    deck = Deck.create!(user: @one, name: "Escape")
    deck.deck_cards.create!(card: seed, quantity: 1)
    twda("esc", [ seed, 1 ], [ candidate, 1 ])
    sign_in_as @one

    get deck_suggestions_path(deck)

    assert_response :success
    assert_select "tbody tr", 1
    assert_includes response.body, "&lt;b&gt;x&lt;/b&gt;"
    assert_includes response.body, "&lt;i&gt;seed&lt;/i&gt;"
    assert_select "tbody b", 0
    assert_select "tbody i", 0
  end

  def rows
    css_select("tbody tr").map { |tr| tr.css("td").map { _1.text.squish } }
  end

  test "the panel has no style parameter: the saved preference drives it and pagination leaves it out (STY-09, USA-52)" do
    extra = (1..55).map { library(101_000 + _1, "Extra %02d" % _1) }
    twda("big", [ @seed, 1 ], *extra.map { [ _1, 1 ] })
    sign_in_as @one
    filters = { section: "all", exclude_present: "1", legal_groups: "1", owned: "0", only_owned: "0" }

    [ true, false ].each do |preference|
      @one.update!(prioritize_style: preference)
      get deck_suggestions_path(@deck)

      assert_select "input[name=style]", 0
      assert_select "th", text: "Afinidade", count: preference ? 1 : 0
      assert_select "nav a[href=?]", deck_suggestions_path(@deck, filters.merge(page: 2)), text: "Próxima"
      assert_select "nav a[href*=?]", "style=", 0
    end
  end

  test "a GET with the style parameter is ignored and writes no preference (USA-50)" do
    sign_in_as @one

    assert_no_changes -> { @one.reload.attributes } do
      get deck_suggestions_path(@deck, style: "0")
    end

    assert_select "th", text: "Afinidade"
  end

  test "the style checkbox reflects the saved preference and submits its own PATCH form (USA-04)" do
    sign_in_as @one

    [ true, false ].each do |preference|
      @one.update!(prioritize_style: preference)
      get deck_suggestions_path(@deck)

      assert_select "turbo-frame#deck_suggestions form[data-controller=auto-submit][action=?]", deck_suggestions_path(@deck) do
        assert_select "input[type=hidden][name=_method][value=patch]"
        assert_select "input[type=hidden][name=prioritize_style][value='0']"
        assert_select "input[type=checkbox][name=prioritize_style][data-action=?]", "change->auto-submit#submit"
        assert_select "input[type=checkbox][name=prioritize_style][checked]", preference ? 1 : 0
        assert_select "label[for=prioritize_style]", "Priorizar meu estilo"
        assert_select "noscript button[type=submit]", text: "Salvar estilo"
      end
      assert_select "button[type=submit]", text: "Salvar estilo", count: 1
      assert_select "[id=section]", 1
    end
  end

  test "PATCH saves the preference and redirects 303 keeping section, filters and page (USA-04, USA-51)" do
    extra = (1..55).map { library(101_000 + _1, "Extra %02d" % _1) }
    twda("big", [ @seed, 1 ], *extra.map { [ _1, 1 ] })
    sign_in_as @one
    get deck_suggestions_path(@deck, section: "library", legal_groups: "0", owned: "1", page: 2)
    fields = css_select("form[data-controller=auto-submit] input[type=hidden]").map { [ _1["name"], _1["value"] ] }.to_h

    patch deck_suggestions_path(@deck), params: fields.except("_method")

    target = deck_suggestions_path(@deck, section: "library", exclude_present: "1", legal_groups: "0", owned: "1", only_owned: "0", page: 2)
    assert_response :see_other
    assert_redirected_to target
    assert_not_includes response.location, "style="
    assert_equal false, @one.reload.prioritize_style

    follow_redirect!
    assert_select "input[type=checkbox][name=prioritize_style]:not([checked])"
    assert_select "select[name=section] option[selected][value=library]"
    assert_select "input[type=checkbox][name=legal_groups]:not([checked])"
    assert_select "input[type=checkbox][name=owned][checked]"
    assert_select "turbo-frame p", /Página 2 de 2/

    patch deck_suggestions_path(@deck), params: { prioritize_style: "1" }
    assert_response :see_other
    assert_equal true, @one.reload.prioritize_style
  end

  test "PATCH leaves out a page that is not a positive integer (USA-51)" do
    sign_in_as @one

    [ "0", "-1", "abc" ].each do |page|
      patch deck_suggestions_path(@deck), params: { prioritize_style: "0", page: }

      assert_response :see_other
      assert_not_includes response.location, "page="
    end
  end

  test "the preference saved on one deck holds on the others (USA-01)" do
    other = Deck.create!(user: @one, name: "Deck B")
    other.deck_cards.create!(card: @seed, quantity: 1)
    other.deck_cards.create!(card: crypt(200_090, "Tremere meu"), quantity: 3).card.card_clans.create!(clan: Clan.find_or_create_by!(name: "Tremere"))
    @ezra.card_clans.create!(clan: Clan.find_by!(name: "Tremere"))
    twda("e1", [ @seed, 1 ], [ @ezra, 1 ])
    @abactor.card_discipline_requirements.create!(discipline: Discipline.find_or_create_by!(abbrev: "dom", name: "Dominate"), group: 0)
    sign_in_as @one
    get deck_suggestions_path(other)
    assert_equal [ "Ezra", "Abactor" ], names # weighted: 2 × 1.25 passes 2 × 0.75

    patch deck_suggestions_path(@deck), params: { prioritize_style: "0" }
    get deck_suggestions_path(other)

    assert_select "input[type=checkbox][name=prioritize_style]:not([checked])"
    assert_select "th", text: "Afinidade", count: 0
    assert_equal [ "Abactor", "Ezra" ], names # F5 order: equal support, by name
  end

  test "PATCH requires the CSRF token (USA-04)" do
    sign_in_as @one
    previous = ActionController::Base.allow_forgery_protection
    begin
      ActionController::Base.allow_forgery_protection = true

      assert_no_changes -> { @one.reload.prioritize_style } do
        patch deck_suggestions_path(@deck), params: { prioritize_style: "0" }
      end
      assert_response :unprocessable_content

      get deck_suggestions_path(@deck)
      token = css_select("form[data-controller=auto-submit] input[name=authenticity_token]").first["value"]

      patch deck_suggestions_path(@deck), params: { prioritize_style: "0", authenticity_token: token }
      assert_response :see_other
      assert_equal false, @one.reload.prioritize_style
    ensure
      ActionController::Base.allow_forgery_protection = previous
    end
  end

  test "PATCH on another user's deck or a missing id is 404 and a visitor goes to login, writing nothing (USA-04)" do
    sign_in_as @two

    with_production_error_pages do
      [ @deck, 0 ].each do |deck|
        assert_no_changes -> { [ @one.reload.attributes, @two.reload.attributes ] } do
          patch deck_suggestions_path(deck), params: { prioritize_style: "0" }
        end
        assert_response :not_found
      end
    end

    delete session_path
    assert_no_changes -> { [ @one.reload.attributes, @two.reload.attributes ] } do
      patch deck_suggestions_path(@deck), params: { prioritize_style: "0" }
    end
    assert_redirected_to new_session_path
  end

  test "style=1 keeps support, frequency and pair and shows the factor and the matched buckets in pt-BR (STY-08, STY-12)" do
    sign_in_as @one

    get deck_suggestions_path(@deck)

    assert_select "th", text: "Afinidade"
    assert_match "Sugestões ordenadas por suporte multiplicado pela afinidade", response.body
    assert_equal [ "Abactor", "Biblioteca", "2", "66,7%", "Seed One: 2 de 3 decks", "1,25 disciplina sem disciplina: 100,0% da sua biblioteca" ], rows.first
    assert_equal [ "Ezra", "Cripta", "1", "33,3%", "Seed One: 1 de 3 decks", "1,00 sem dimensão comparável" ], rows.last
    assert_no_match(/\bnone\b/, response.body)
  end

  test "the pair says '1 de 1 deck' in the singular (G-06)" do
    @one.update!(prioritize_style: false)
    lone = library(100_050, "Lone Seed")
    solo = library(100_051, "Solo Card")
    @deck.deck_cards.create!(card: lone, quantity: 1)
    twda("d4", [ lone, 1 ], [ solo, 1 ])
    sign_in_as @one

    get deck_suggestions_path(@deck)

    assert_equal "Lone Seed: 1 de 1 deck", rows.find { _1.first == "Solo Card" }.last
  end

  test "the main seed is a bold link out of the frame and the other pairs sit in a closed section (USA-39, USA-40, USA-54)" do
    beta = library(100_070, "Seed Beta")
    alfa = library(100_071, "Seed Alfa")
    [ beta, alfa ].each { @deck.deck_cards.create!(card: _1, quantity: 1) }
    twda("p1", [ beta, 1 ], [ @abactor, 1 ])
    twda("p2", [ alfa, 1 ], [ @abactor, 1 ])
    sign_in_as @one

    get deck_suggestions_path(@deck)

    abactor = css_select("tbody tr").find { _1.at_css("td a").text == "Abactor" }
    assert_select abactor, "td > strong > a[href=?][data-turbo-frame=_top]", card_path(@seed), text: "Seed One"
    assert_select abactor, "strong", 1
    assert_select abactor, "details:not([open])", 1
    assert_select abactor, "details > summary", "Ver outros pares (2)"
    assert_equal [ "Seed Alfa: 1 de 1 deck", "Seed Beta: 1 de 1 deck" ], abactor.css("details li").map { _1.text.squish }
    assert_equal [ card_path(alfa), card_path(beta) ], abactor.css("details li a[data-turbo-frame=_top]").map { _1["href"] }

    ezra = css_select("tbody tr").find { _1.at_css("td a").text == "Ezra" }
    assert_select ezra, "strong a", "Seed One"
    assert_select ezra, "details", 0
  end

  test "the factor shows the four ordering decimals, so 1.125 is not rounded to 1,13 (G-04)" do
    [ [ @seed, "Action" ], [ @abactor, "Reaction" ] ].each do |card, type|
      card.card_card_types.create!(card_type: CardType.find_or_create_by!(name: type))
    end
    filler = library(100_060, "Filler")
    filler.card_card_types.create!(card_type: CardType.find_by!(name: "Action"))
    @deck.deck_cards.create!(card: filler, quantity: 2) # type Action 4; discipline: none 4
    react = library(100_061, "React")
    react.card_card_types.create!(card_type: CardType.find_by!(name: "Reaction"))
    @deck.deck_cards.create!(card: react, quantity: 2) # type Reaction 2: 2/4 of the top
    sign_in_as @one

    get deck_suggestions_path(@deck)

    assert_match(/\A1,125 /, rows.find { _1.first == "Abactor" }.last)
  end

  test "a comparable candidate with no bucket in the profile says so and gets the lowest factor (STY-08, STY-12)" do
    @abactor.card_discipline_requirements.create!(discipline: Discipline.find_or_create_by!(abbrev: "dom", name: "Dominate"), group: 0)
    sign_in_as @one

    get deck_suggestions_path(@deck)

    assert_equal [ "Abactor", "Biblioteca", "2", "66,7%", "Seed One: 2 de 3 decks", "0,75 nenhum no seu perfil" ], rows.first
  end

  test "a clan match is explained over the crypt (STY-08, STY-12)" do
    @ezra.card_clans.create!(clan: Clan.find_or_create_by!(name: "Tremere"))
    mine = Deck.create!(user: @one, name: "Tremere deck")
    mine.deck_cards.create!(card: @ezra, quantity: 3)
    sign_in_as @one

    get deck_suggestions_path(@deck, exclude_present: "0")

    ezra = rows.find { _1.first == "Ezra" }
    assert_equal "1,25 #{CardsHelper::CLAN_ICONS["Tremere"]}clã Tremere: 100,0% da sua cripta", ezra.last
    assert_select "small .icon--clan[aria-hidden=true]", text: CardsHelper::CLAN_ICONS["Tremere"]
  end

  test "the affinity explanation escapes the profile bucket names (G-02)" do
    @ezra.card_clans.create!(clan: Clan.find_or_create_by!(name: "<script>x</script>"))
    mine = Deck.create!(user: @one, name: "Escape")
    mine.deck_cards.create!(card: @ezra, quantity: 3)
    sign_in_as @one

    get deck_suggestions_path(@deck, exclude_present: "0")

    assert_response :success
    assert_includes response.body, "&lt;script&gt;x&lt;/script&gt;"
    assert_select "tbody script", 0
  end

  test "style=1 with a non-empty profile still honors legal_groups and owned (G-03)" do
    own(@abactor, 2)
    sign_in_as @one

    get deck_suggestions_path(@deck, legal_groups: "1", owned: "1")

    assert_response :success
    assert_select "th", text: "Afinidade"
    assert_equal [ "Abactor", "Ezra" ], names
    assert_select "tbody tr:first-child td", text: /2/ # owned copies of Abactor
  end

  test "style=1 past the last page offers the last page and no previous link (G-03)" do
    extra = (1..55).map { library(101_000 + _1, "Extra %02d" % _1) }
    twda("big", [ @seed, 1 ], *extra.map { [ _1, 1 ] })
    sign_in_as @one

    get deck_suggestions_path(@deck, page: 9)

    assert_response :success
    assert_select "th", text: "Afinidade"
    assert_select "tbody tr", 0
    assert_select "a", text: "Ir para a última página"
    assert_select "nav a", text: "Anterior", count: 0
  end

  test "style=0 has no affinity column nor explanation and keeps the F5 order (STY-09)" do
    @one.update!(prioritize_style: false)
    sign_in_as @one

    get deck_suggestions_path(@deck)

    assert_select "th", text: "Afinidade", count: 0
    assert_no_match "Sugestões ordenadas por suporte", response.body
    assert_equal [ "Abactor", "Ezra" ], names
    assert_equal [ "Abactor", "Biblioteca", "2", "66,7%", "Seed One: 2 de 3 decks" ], rows.first
  end

  test "is read-only: the GET changes neither the cards nor updated_at (SUG-10)" do
    sign_in_as @one

    assert_no_changes -> { [ @deck.deck_cards.count, @deck.reload.updated_at ] } do
      get deck_suggestions_path(@deck, owned: "1")
    end
  end

  test "LAY-38 the affinity explanation draws the svg of a matched card type" do
    mine = Deck.create!(user: @one, name: "Perfil")
    mine.deck_cards.create!(card: @abactor, quantity: 3)
    @abactor.card_card_types.create!(card_type: CardType.find_or_create_by!(name: "Master"))
    sign_in_as @one

    get deck_suggestions_path(@deck, exclude_present: "0")

    assert_select "tbody td small", text: /tipo Master/ do
      assert_select "svg[data-krcg='icon/master'][aria-hidden=true]"
    end
  end

  def compact(**params)
    get deck_suggestions_path(@deck, panel: "compact", **params)
  end

  def compact_rows
    css_select("turbo-frame#deck_suggestions li.deck-suggestion")
  end

  test "LAY-68 the compact list shows a library row and a crypt row with capacity, type or clan and group, and the rounded frequency" do
    @one.update!(prioritize_style: false)
    @ezra.update!(capacity: 7)
    @ezra.card_clans.create!(clan: Clan.find_or_create_by!(name: "Nosferatu"))
    sign_in_as @one

    compact

    assert_response :success
    library = compact_rows.find { _1.at_css("a").text == "Abactor" }
    assert_equal "Master em 67% dos TWDA", library.at_css(".deck-suggestion-meta").text.squish
    assert library.at_css("svg[data-krcg='icon/master'][aria-hidden=true]")
    crypt = compact_rows.find { _1.at_css("a").text == "Ezra" }
    assert_equal "Nosferatu · G3 em 33% dos TWDA", crypt.at_css(".deck-suggestion-meta").text.squish
    assert_match(/\b7\z/, crypt.at_css(".deck-line-capacity").text.squish)
    assert_equal card_path(@ezra), crypt.at_css("a")["href"]
    assert_equal "_top", crypt.at_css("a")["data-turbo-frame"]
    assert_select "turbo-frame#deck_suggestions button", text: "Adicionar", count: 3
  end

  test "LAY-68 a card already in the deck stays in the list with its copies (D7 = A)" do
    @one.update!(prioritize_style: false)
    sign_in_as @one

    compact

    assert_equal [ "Seed One", "Abactor", "Ezra" ], compact_rows.map { _1.at_css("a").text }
    assert_equal "2x no deck", compact_rows.first.at_css(".deck-suggestion-copies").text
    assert_nil compact_rows.last.at_css(".deck-suggestion-copies")
  end

  test "LAY-68 the bracket is the candidates' total and only six rows are drawn (D8 = B)" do
    @one.update!(prioritize_style: false)
    extra = 8.times.map { library(110_000 + _1, "Extra #{_1}") }
    twda("d4", [ @seed, 1 ], *extra.map { [ _1, 1 ] })
    sign_in_as @one

    compact

    assert_equal 6, compact_rows.size
    assert_select "turbo-frame#deck_suggestions h2 .deck-bracket", "[11]"
  end

  test "LAY-69 each tab shows the total of its section in the bracket, and an invalid tab is Todas, without saving" do
    @one.update!(prioritize_style: false)
    sign_in_as @one

    { "crypt" => [ "[1]", [ "Ezra" ] ], "library" => [ "[2]", [ "Seed One", "Abactor" ] ], "all" => [ "[3]", [ "Seed One", "Abactor", "Ezra" ] ],
      "nope" => [ "[3]", [ "Seed One", "Abactor", "Ezra" ] ] }.each do |tab, (bracket, names)|
      assert_no_changes -> { [ @one.reload.attributes, @deck.deck_cards.pluck(:quantity), @deck.reload.updated_at ] } do
        compact(section: tab)
      end
      assert_select "turbo-frame#deck_suggestions h2 .deck-bracket", bracket
      assert_equal names, compact_rows.map { _1.at_css("a").text }, tab
    end

    compact(section: "crypt")
    assert_select "nav[aria-label=?] a.nav-link.active[aria-current=page]", "Filtrar sugestões da TWDA", text: "Cripta"
    assert_select "nav a.nav-link[href=?]", deck_suggestions_path(@deck, panel: "compact", section: "library"), text: "Biblioteca"
  end

  test "LAY-71 the compact list links to the full page in the whole window, which keeps its own filters" do
    sign_in_as @one

    compact

    assert_select "turbo-frame#deck_suggestions a[href=?][data-turbo-frame=_top]", deck_suggestions_path(@deck), text: "Ver todas as sugestões"

    get deck_suggestions_path(@deck)
    assert_select "turbo-frame#deck_suggestions select[name=section]"
    assert_select "turbo-frame#deck_suggestions table tbody tr", 2
    assert_select "li.deck-suggestion", 0
  end

  test "LAY-72 a deck with no cards and a tab without candidates show their texts" do
    empty = Deck.create!(user: @one, name: "Vazio")
    sign_in_as @one

    get deck_suggestions_path(empty, panel: "compact")
    assert_select "turbo-frame#deck_suggestions p", "Adicione cartas ao deck para ver sugestões baseadas nos decks vencedores."
    assert_select "li.deck-suggestion", 0

    @ezra.destroy!
    Twda::DeckCard.where(card_id: @ezra.id).delete_all
    compact(section: "crypt")
    assert_select "turbo-frame#deck_suggestions p", "Nenhuma sugestão disponível ainda."
    assert_select "turbo-frame#deck_suggestions h2 .deck-bracket", "[0]"
  end

  test "LAY-106 the header has the trophy tile beside the title and the tabs beside it, in the same row" do
    @one.update!(prioritize_style: false)
    sign_in_as @one

    compact

    assert_select "turbo-frame#deck_suggestions .deck-suggestions-header" do
      assert_select "h2#deck-suggestions-title > .deck-tile > svg.icon-trophy", 1
      assert_select "h2 + nav[aria-label=?] .nav.nav-pills a.nav-link", "Filtrar sugestões da TWDA", 3
    end
  end

  test "LAY-115 the tabs are one group of links where only the current one is active and carries aria-current" do
    @one.update!(prioritize_style: false)
    sign_in_as @one

    compact

    assert_select ".deck-suggestions-header nav[aria-label=?] > .nav.nav-pills", "Filtrar sugestões da TWDA", 1
    assert_select ".deck-suggestions-header .nav-pills a.nav-link.active[aria-current=page]", 1
    assert_select ".deck-suggestions-header .nav-pills a.nav-link:not(.active):not([aria-current])", 2
  end

  test "LAY-116 the suggested name is a plain link to the card, with no inline underline" do
    @one.update!(prioritize_style: false)
    sign_in_as @one

    compact

    names = css_select("li.deck-suggestion .deck-suggestion-name > a")
    assert_equal 3, names.size
    names.each { assert_nil _1["style"] }
  end

  test "LAY-106 the type or the clan is a chip, and + Adicionar keeps its text in a span after the icon" do
    @one.update!(prioritize_style: false)
    @ezra.card_clans.create!(clan: Clan.find_or_create_by!(name: "Nosferatu"))
    sign_in_as @one

    compact

    library = compact_rows.find { _1.at_css("a").text == "Abactor" }
    assert_equal [ "Master" ], library.css(".deck-suggestion-meta .badge.deck-suggestion-chip").map { _1.text.squish }
    crypt = compact_rows.find { _1.at_css("a").text == "Ezra" }
    assert_equal [ "Nosferatu" ], crypt.css(".deck-suggestion-meta .badge.deck-suggestion-chip").map { _1.text.squish }
    assert_equal 3, css_select("li.deck-suggestion button.deck-suggestion-add > svg.icon-plus-lg + span").size
    assert_equal [ "Adicionar" ], css_select("li.deck-suggestion button.deck-suggestion-add > span").map { _1.text.strip }.uniq
  end

  test "LAY-106 the empty states keep the tile and the title, with the tabs only when the deck has seeds" do
    empty = Deck.create!(user: @one, name: "Vazio")
    sign_in_as @one

    get deck_suggestions_path(empty, panel: "compact")
    assert_select ".deck-suggestions-header h2 .deck-tile svg.icon-trophy", 1
    assert_select ".deck-suggestions-header nav", 0

    @ezra.destroy!
    Twda::DeckCard.where(card_id: @ezra.id).delete_all
    compact(section: "crypt")
    assert_select ".deck-suggestions-header .deck-tile svg.icon-trophy", 1
    assert_select ".deck-suggestions-header nav a.nav-link.active", text: "Cripta"
    assert_select "p.deck-detail-empty", "Nenhuma sugestão disponível ainda."
  end

  def submit_add(form)
    post form["action"], params: form.css("input[name]").to_h { [ _1["name"], _1["value"] ] }.reject { |name, _| name == "authenticity_token" }
  end

  test "LAY-70 each row posts one copy of its card to the deck through a form that leaves the frame" do
    sign_in_as @one

    compact

    form = css_select("li.deck-suggestion form").find { _1.at_css("input[name='deck_card[card_id]'][value='#{@abactor.id}']") }
    assert_equal [ deck_cards_path, "post", "_top" ], [ form["action"], form["method"], form["data-turbo-frame"] ]
    assert_equal [ @deck.id.to_s, "1" ], [ "deck_id", "quantity" ].map { form.at_css("input[name='deck_card[#{_1}]']")["value"] }
    assert_equal "Adicionar", form.at_css("button").text.strip
    assert form.at_css("button svg.icon-plus-lg")
  end

  test "LAY-70 adding a new card puts one copy in the deck and reloads the page with the notice" do
    sign_in_as @one
    compact

    form = css_select("li.deck-suggestion form").find { _1.at_css("input[name='deck_card[card_id]'][value='#{@abactor.id}']") }
    assert_difference -> { @deck.deck_cards.count }, 1 do
      submit_add(form)
    end

    assert_redirected_to deck_path(@deck)
    assert_equal "Carta adicionada ao deck.", flash[:notice]
    assert_equal 1, @deck.deck_cards.find_by!(card: @abactor).quantity
  end

  test "LAY-70 adding a card already in the deck sums one copy to its line" do
    sign_in_as @one
    compact

    form = css_select("li.deck-suggestion form").find { _1.at_css("input[name='deck_card[card_id]'][value='#{@seed.id}']") }
    assert_no_difference -> { @deck.deck_cards.count } do
      submit_add(form)
    end

    assert_redirected_to deck_path(@deck)
    assert_equal 3, @deck.deck_cards.find_by!(card: @seed).quantity
  end

  test "LAY-70 a failed add at 999 changes nothing and shows the error on the card page (D9 = A)" do
    @deck.deck_cards.find_by!(card: @seed).update!(quantity: 999)
    sign_in_as @one
    compact

    form = css_select("li.deck-suggestion form").find { _1.at_css("input[name='deck_card[card_id]'][value='#{@seed.id}']") }
    submit_add(form)

    assert_response :unprocessable_content
    assert_equal 999, @deck.deck_cards.find_by!(card: @seed).quantity
    assert_select "h1", @seed.name
    assert_select "ul.error li"
  end

  test "LAY-73 a deck that is another person's is not found in the compact frame, public or private, and a visitor goes to login" do
    [ false, true ].each do |visibility|
      deck = Deck.create!(user: @one, name: "Theirs #{visibility}", public: visibility)
      deck.deck_cards.create!(card: @seed, quantity: 1)
      sign_in_as @two
      with_production_error_pages do
        get deck_suggestions_path(deck, panel: "compact")
        assert_response :not_found
        assert_select "li.deck-suggestion", 0
      end
    end

    delete session_path
    compact
    assert_redirected_to new_session_path
  end

  test "LAY-74 the previews of the suggestions open Presença TWDA with the frequency, the image only when it is local, with ids of their own" do
    @one.update!(prioritize_style: false)
    sign_in_as @one

    compact

    ids = css_select("[id]").map { _1["id"] }
    assert_equal ids.uniq, ids
    assert_select "turbo-frame#deck_suggestions [data-controller=card-preview] #suggestion-preview[data-card-preview-target=panel][hidden]"
    assert_select "template[id^=suggestion-preview-template-]", 3
    assert_empty ids.grep(/\Acard-preview/)
    rows = compact_rows
    assert_equal "suggestion-preview-template-0", rows.first.at_css("a")["data-card-preview-template-param"]
    assert_equal "suggestion-preview-template-0", rows.first.at_css("button[data-action='card-preview#toggle']")["data-card-preview-template-param"]
    assert_equal "suggestion-preview", rows.first.at_css("button[data-action='card-preview#toggle']")["aria-controls"]
    template = Nokogiri::HTML.fragment(css_select("template#suggestion-preview-template-1").first.inner_html)
    assert_equal [ "Presença TWDA", "67%" ], template.css("dl dt:last-of-type, dl dd:last-of-type").map(&:text)
    assert_equal "Abactor", template.at_css(".deck-card-preview-name").text
    assert_equal [ "/card-images/abactor.jpg" ], template.css("img").map { _1["src"] }
    [ 0, 2 ].each do |index|
      assert_nil Nokogiri::HTML.fragment(css_select("template#suggestion-preview-template-#{index}").first.inner_html).at_css("img"), "no local file, no img"
    end
  end

  test "LAY-89 the preview of the suggestions stays open from the link to the panel" do
    @one.update!(prioritize_style: false)
    sign_in_as @one

    compact

    assert_select "turbo-frame#deck_suggestions li.deck-suggestion a[data-action='mouseenter->card-preview#show focus->card-preview#show mouseleave->card-preview#hide blur->card-preview#hide']", minimum: 1
    assert_select "#suggestion-preview[data-card-preview-target=panel][data-action='mouseenter->card-preview#keep focusin->card-preview#keep mouseleave->card-preview#hide focusout->card-preview#hide']", 1
  end

  test "LAY-85 a suggestion opens on the image, with the text hidden and the flip button" do
    @one.update!(prioritize_style: false)
    sign_in_as @one

    compact

    template = Nokogiri::HTML.fragment(css_select("template[id^=suggestion-preview-template-]").find { _1.inner_html.include?("<img") }.inner_html)
    assert_equal 1, template.css("[data-card-preview-target=image] img[src^='/card-images/']").size
    assert_not_nil template.at_css("[data-card-preview-target=text][hidden]")
    button = template.at_css("button[data-action='card-preview#flip']")
    assert_equal [ "Mostrar texto da carta", "Mostrar texto da carta", "false" ], [ button["aria-label"], button["title"], button["aria-pressed"] ]
    assert_not_nil button.at_css("svg.icon-arrow-repeat")
  end
end
