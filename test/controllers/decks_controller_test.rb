require "test_helper"

class DecksControllerTest < ActionDispatch::IntegrationTest
  include ProductionErrorPagesHelper

  setup do
    @one = users(:one)
    @two = users(:two)
    @vampire = Card.create!(id: 200_001, kind: :crypt, name: "Alan Sovereign", card_type: "Vampire", crypt_group: "3")
    @action = Card.create!(id: 100_001, kind: :library, name: "Abactor", card_type: "Action")
  end

  test "requires a session for the list, the form and creation (DECK-05)" do
    get decks_path
    assert_redirected_to new_session_path

    get new_deck_path
    assert_redirected_to new_session_path

    assert_no_difference -> { Deck.count } do
      post decks_path, params: { deck: { name: "Anon" } }
    end
    assert_redirected_to new_session_path
  end

  test "creates a private deck owned by the signed-in user and redirects to it (DECK-01)" do
    sign_in_as @one

    assert_difference -> { @one.decks.count }, 1 do
      post decks_path, params: { deck: { name: "My Deck", user_id: @two.id } }
    end

    deck = @one.decks.sole
    assert_redirected_to deck_path(deck)
    assert_match %r{/decks/#{deck.id}-my-deck\z}, response.location
    assert_equal [ "My Deck", false ], [ deck.name, deck.public ]
    assert_equal 0, @two.decks.count
  end

  test "rejects an invalid name with 422 and a pt-BR message" do
    sign_in_as @one

    [ "", "x" * 101, "two\nlines" ].each do |name|
      assert_no_difference -> { Deck.count } do
        post decks_path, params: { deck: { name: } }
      end
      assert_response :unprocessable_content, "name #{name.inspect}"
      assert_select "ul li", /Nome/
      assert_select "form input[name='deck[name]']"
    end
  end

  test "shows the new deck form" do
    sign_in_as @one

    get new_deck_path

    assert_response :success
    assert_select "h1", "Novo deck"
    assert_select "form[action=?] input[name='deck[name]']", decks_path
  end

  test "LAY-17 the new deck page has the back link, title, description and a separate form panel" do
    sign_in_as @one

    get new_deck_path

    assert_select ".deck-new-header a[href=?]", decks_path, "Voltar aos decks"
    assert_select ".deck-new-header h1", "Novo deck"
    assert_select ".deck-new-header p", "Crie um rascunho de deck para montar cripta e biblioteca no editor."
    assert_select ".deck-new-header + .deck-new-form form[action=?]", decks_path
  end

  test "LAY-29 four suggestion chips are plain buttons with the names, inside the field's controller and never submit" do
    sign_in_as @one

    get new_deck_path

    assert_select "[data-controller=name-suggestion] input[name='deck[name]'][placeholder=?][data-name-suggestion-target=input]", "Ex.: Tzimisce Wall Bleed"
    assert_select "[data-controller=name-suggestion] span", "Sugestões:"
    assert_select "button.name-suggestion[type=button][data-action='name-suggestion#fill']:not(.btn)", 4
    assert_equal [ "Brujah Rush V5", "Toreador Bleed", "Malkavian Stealth & Bleed", "Ventrue Lawfirm Vote" ], css_select("button.name-suggestion").map { _1.text.strip }
  end

  test "LAY-19 cancel goes back to the list and creates nothing" do
    sign_in_as @one

    assert_no_difference -> { Deck.count } do
      get new_deck_path
      assert_select "a.btn[href=?]", decks_path, "Cancelar"
      assert_select "a.btn[href=?] > svg.icon-x-lg:first-child", decks_path
      get decks_path
    end

    assert_response :success
  end

  test "LAY-21 an invalid name is a 422 that keeps the value, shows the error and creates nothing" do
    sign_in_as @one
    name = "x" * 101

    assert_no_difference -> { Deck.count } do
      post decks_path, params: { deck: { name: } }
    end

    assert_response :unprocessable_content
    assert_select "input[name='deck[name]'][value=?]", name
    assert_select "ul.error li", /Nome/
    assert_select "button.name-suggestion", 4
  end

  test "lists only the signed-in user's decks, most recently updated first (DECK-03)" do
    old = Deck.create!(user: @one, name: "Old deck", updated_at: 2.days.ago)
    recent = Deck.create!(user: @one, name: "Recent deck", public: true, updated_at: 1.hour.ago)
    Deck.create!(user: @two, name: "Other deck")
    sign_in_as @one

    get decks_path

    assert_response :success
    assert_select "h1", "Meus decks"
    assert_select "tbody tr", 2
    assert_select "tbody tr:nth-child(1) td:nth-child(1) a[href=?]", deck_path(recent), "Recent deck"
    assert_select "tbody tr:nth-child(1) td:nth-child(2)", "Público"
    assert_select "tbody tr:nth-child(2) td:nth-child(1) a[href=?]", deck_path(old), "Old deck"
    assert_select "tbody tr:nth-child(2) td:nth-child(2)", "Privado"
    assert_no_match "Other deck", response.body
  end

  # --- badge of TWDA copies (USA-16..18, USA-21, USA-56) -----------------------

  BADGE_TEXT = "3 cópias de 2 cartas não reconhecidas no catálogo".freeze

  # Copies a TWDA deck through the real flow; each count in `missing` is an unresolved line.
  def copy_twda_deck(external_id, name:, missing:)
    event = Twda::Event.find_or_create_by!(identity_key: "marato") { _1.assign_attributes(name: "La Marató", date: "2021-12-19") }
    source = Twda::Deck.create!(external_id:, name:, event:)
    source.deck_cards.create!(card: @action, external_card_id: @action.id, kind: "library", count: 4, position: 0,
                              printed_name: @action.name)
    missing.each_with_index do |count, index|
      source.deck_cards.create!(card: nil, external_card_id: 999_001 + index, kind: "library", count:,
                                position: index + 1, printed_name: "Ghost #{index}")
    end
    post twda_deck_copy_path(external_id)
    Deck.order(:id).last
  end

  def name_cell(deck) = "tbody td:first-child:has(a[href='#{deck_path(deck)}'])"

  test "only a copy with unrecognized cards has the icon badge, linked to its source (USA-16, USA-17, USA-18, USA-56)" do
    sign_in_as @one
    missing = copy_twda_deck("10009", name: "With missing", missing: [ 1, 2 ])
    complete = copy_twda_deck("10010", name: "Complete", missing: [])
    common = Deck.create!(user: @one, name: "Common")

    get decks_path

    assert_select ".twda-origin-badge", 1
    assert_select "#{name_cell(missing)} a.twda-origin-badge[href=?][title=?][aria-label=?][tabindex='0']",
                  twda_deck_path("10009"), BADGE_TEXT, BADGE_TEXT, text: "⚠"
    [ complete, common ].each { assert_select "#{name_cell(_1)} .twda-origin-badge", 0 }
  end

  test "after the source deck is gone the badge stays without a link (USA-56)" do
    sign_in_as @one
    deck = copy_twda_deck("10009", name: "With missing", missing: [ 1, 2 ])
    Twda::Deck.where(external_id: "10009").delete_all

    get decks_path

    assert_select "#{name_cell(deck)} span.twda-origin-badge[role=img][title=?][aria-label=?][tabindex='0']",
                  BADGE_TEXT, BADGE_TEXT, text: "⚠"
    assert_select "a.twda-origin-badge", 0
  end

  test "another user sees neither the copy nor its badge in the listing (USA-21)" do
    sign_in_as @one
    deck = copy_twda_deck("10009", name: "With missing", missing: [ 1, 2 ])
    delete session_path
    sign_in_as @two

    get decks_path

    assert_response :success
    assert_select "a[href=?]", deck_path(deck), 0
    assert_select ".twda-origin-badge", 0
  end

  test "the page of a copy has no source line and no badge (USA-56)" do
    sign_in_as @one
    deck = copy_twda_deck("10009", name: "With missing", missing: [ 1, 2 ])

    get deck_path(deck)

    assert_response :success
    assert_no_match "Copiado de", response.body
    assert_select ".twda-origin-badge", 0
    assert_select "a[href=?]", twda_deck_path("10009"), 0
  end

  test "the listing runs the same number of queries with one or three copies" do
    sign_in_as @one
    copy_twda_deck("10009", name: "First", missing: [ 1 ])
    get decks_path # warm-up: session and schema queries
    one_copy = query_count { get decks_path }
    copy_twda_deck("10010", name: "Second", missing: [ 1 ])
    copy_twda_deck("10011", name: "Third", missing: [ 1 ])

    assert_equal one_copy, query_count { get decks_path }
    assert_select ".twda-origin-badge", 3
  end

  test "shows the empty state with a link to create a deck" do
    sign_in_as @one
    Deck.create!(user: @two, name: "Other deck")

    get decks_path

    assert_response :success
    assert_select "p", /Você ainda não tem decks/
    assert_select "a[href=?]", new_deck_path, text: "Crie seu primeiro deck"
    assert_select "tbody", 0
  end

  test "LAY-14 the header has the title, badge, description, new deck button and the four metrics in order" do
    Deck.create!(user: @one, name: "A", public: true).deck_cards.create!(card: @vampire, quantity: 12)
    Deck.create!(user: @one, name: "B").deck_cards.create!(card: @vampire, quantity: 13)
    sign_in_as @one

    get decks_path

    assert_select ".decks-header h1", "Meus decks"
    assert_select ".decks-header .decks-total", "2 decks"
    assert_select ".decks-header p", "Gerencie suas listas pessoais, visibilidade e legalidade no formato padrão."
    assert_select ".decks-header a[href=?]", new_deck_path, "Novo deck"
    assert_select ".decks-header a[href=?]", style_profile_path, "Meu estilo"
    assert_select ".decks-header dl.row-cols-1.row-cols-md-2"
    assert_equal [ "Total de decks", "Cripta média", "Biblioteca média", "Legalidade" ], css_select(".deck-metric dt").map { _1.text.strip }
    assert_equal [ "2 Públicos 1", "12,5 Mín. 12", "— 60–90", "0 de 2 legais Standard" ], css_select(".deck-metric dd").map { _1.text.squish }
    assert_select ".decks-header table", 0
    assert_select "table", 1
  end

  test "LAY-16 without decks shows no average, no legality count and the action to create one" do
    sign_in_as @one

    get decks_path

    assert_equal [ "0 Públicos 0", "— Mín. 12", "— 60–90", "Nenhum deck Standard" ], css_select(".deck-metric dd").map { _1.text.squish }
    assert_select "a[href=?]", new_deck_path, text: "Crie seu primeiro deck"
    assert_select "table", 0
  end

  test "LAY-15 the legality card names the format at its right" do
    sign_in_as @one

    get decks_path

    assert_select ".deck-metric.h-100 dt", "Legalidade"
    assert_select ".deck-metric dd > span", "Standard"
  end

  test "LAY-36 the table keeps the five columns and the TWDA badge next to the name" do
    sign_in_as @one
    copy = copy_twda_deck("10009", name: "With missing", missing: [ 1 ])

    get decks_path

    assert_equal [ "Nome", "Visibilidade", "Cripta", "Biblioteca", "Legalidade" ], css_select("thead th").map { _1.text.strip }
    assert_select "#{name_cell(copy)} .twda-origin-badge", 1
  end

  test "shows section totals and the legal or illegal badge" do
    legal = Deck.create!(user: @one, name: "Legal deck")
    legal.deck_cards.create!(card: @vampire, quantity: 12)
    legal.deck_cards.create!(card: @action, quantity: 60)
    draft = Deck.create!(user: @one, name: "Draft deck")
    draft.deck_cards.create!(card: @action, quantity: 3)
    draft.update_column(:updated_at, 1.day.ago)
    sign_in_as @one

    get decks_path

    assert_select "tbody tr:nth-child(1)" do
      assert_select "td:nth-child(3)", "12"
      assert_select "td:nth-child(4)", "60"
      assert_select "td:nth-child(5)", "Legal"
    end
    assert_select "tbody tr:nth-child(2)" do
      assert_select "td:nth-child(3)", "0"
      assert_select "td:nth-child(4)", "3"
      assert_select "td:nth-child(5)", "Ilegal"
    end
  end

  test "the layout shows the decks link only with a session" do
    get cards_path
    assert_select "nav a[href=?]", decks_path, 0

    sign_in_as @one
    get cards_path
    assert_select "nav a[href=?]", decks_path, text: "Meus decks"
    assert_select "#sidebar [aria-labelledby=sidebar-inventory] a[href=?]", decks_path, text: "Meus decks"
    assert_select "body > nav #account-menu a.dropdown-item[href=?]", decks_path, text: "Meus decks"
  end

  def vampire(id:, name:, group:, capacity:, clan:, advanced: false)
    card = Card.create!(id:, kind: :crypt, name:, card_type: "Vampire", crypt_group: group, capacity:, advanced:)
    card.card_clans.create!(clan: Clan.find_or_create_by!(name: clan))
    card
  end

  def library_card(id:, name:, type:, discipline: nil)
    card = Card.create!(id:, kind: :library, name:, card_type: type)
    card.card_card_types.create!(card_type: CardType.find_or_create_by!(name: type))
    if discipline
      card.card_discipline_requirements.create!(discipline: Discipline.find_or_create_by!(abbrev: discipline.first, name: discipline.last), group: 0)
    end
    card
  end

  def query_count
    count = 0
    counter = ->(*, payload) { count += 1 unless %w[SCHEMA TRANSACTION].include?(payload[:name]) }
    ActiveSupport::Notifications.subscribed(counter, "sql.active_record") { yield }
    count
  end

  test "shows the owner's crypt and library lines with quantities (DECK-03)" do
    deck = Deck.create!(user: @one, name: "My Deck", public: true)
    deck.deck_cards.create!(card: @vampire, quantity: 2)
    deck.deck_cards.create!(card: @action, quantity: 4)
    other = Deck.create!(user: @two, name: "Their Deck")
    other.deck_cards.create!(card: library_card(id: 100_002, name: "Blood Doll", type: "Master"), quantity: 9)
    sign_in_as @one

    get deck_path(deck)

    assert_response :success
    assert_select "h1", "My Deck"
    assert_select "h2#deck-crypt", "Cripta [2]"
    assert_select "h2#deck-library", "Biblioteca [4]"
    assert_select "section[aria-labelledby=deck-crypt] li.deck-line", 1
    assert_select "section[aria-labelledby=deck-crypt] li.deck-line input[type=number][name='deck_card[quantity]'][value='2']", 1
    assert_select "section[aria-labelledby=deck-crypt] li.deck-line a[href=?]", card_path(@vampire), "Alan Sovereign"
    assert_select "section[aria-labelledby=deck-library] li.deck-line", 1
    assert_select "section[aria-labelledby=deck-library] li.deck-line input[type=number][name='deck_card[quantity]'][value='4']", 1
    assert_select "section[aria-labelledby=deck-library] li.deck-line a[href=?]", card_path(@action), "Abactor"
    assert_no_match "Blood Doll", response.body
  end

  test "another user cannot read a private deck page (DECK-03)" do
    deck = Deck.create!(user: @one, name: "My Deck")
    deck.deck_cards.create!(card: @action, quantity: 4)

    sign_in_as @two
    get deck_path(deck)
    assert_response :not_found
    assert_select "a[href=?]", card_path(@action), 0
  end

  def public_deck
    deck = Deck.create!(user: @one, name: "Secret Sauce", public: true)
    deck.deck_cards.create!(card: @vampire, quantity: 2)
    deck.deck_cards.create!(card: @action, quantity: 4)
    deck
  end

  def assert_read_only_page(deck)
    assert_response :success
    assert_select "h1", "Secret Sauce"
    assert_select "main li.deck-line", 2
    assert_select "main li.deck-line .deck-line-count", 2
    assert_select "a[href=?]", deck_export_path(deck, format: :txt)
    assert_select "a[href=?]", edit_deck_path(deck), 0
    assert_select "a[href=?]", new_deck_import_path(deck), 0
    assert_select "a", text: "Voltar aos decks", count: 0
    assert_select "main form[method=post]", 0
    assert_select "form[action*='/cards/']", 0
    assert_select "input[name='deck_card[quantity]']", 0
  end

  test "a visitor reads a public deck without any owner control (DECK-18)" do
    deck = public_deck

    get deck_path(deck)

    assert_read_only_page(deck)
  end

  test "another signed-in user reads a public deck without any owner control (DECK-18)" do
    deck = public_deck
    sign_in_as @two

    get deck_path(deck)

    assert_read_only_page(deck)
  end

  test "after the owner unpublishes, the visitor gets 404 and the owner still reads it (DECK-19)" do
    deck = public_deck
    get deck_path(deck)
    assert_response :success

    sign_in_as @one
    patch deck_path(deck), params: { deck: { name: "Secret Sauce", public: "0" } }
    get deck_path(deck)
    assert_response :success
    assert_select "a[href=?]", edit_deck_path(deck), "Editar"
    delete session_path

    get deck_path(deck)
    assert_response :not_found
  end

  test "the owner reads a private deck signed in with every control (DECK-19)" do
    deck = Deck.create!(user: @one, name: "Private One")
    sign_in_as @one

    get deck_path(deck)

    assert_response :success
    assert_select "a[href=?]", edit_deck_path(deck)
    assert_select "a[href=?]", new_deck_import_path(deck)
    assert_select "form[method=post][action=?] input[name=_method][value=delete]", deck_path(deck)
  end

  test "the owner sees the lazy suggestions frame with pt-BR loading text and no suggestion query (SUG-10, SUG-11)" do
    deck = Deck.create!(user: @one, name: "My Deck")
    deck.deck_cards.create!(card: @action, quantity: 4)
    sign_in_as @one

    queries = []
    collector = ->(*, payload) { queries << payload[:sql] }
    ActiveSupport::Notifications.subscribed(collector, "sql.active_record") { get deck_path(deck) }

    assert_response :success
    assert_select "turbo-frame#deck_suggestions[src=?][loading=lazy]", deck_suggestions_path(deck, panel: "compact") do
      assert_select "h2", "Sugestões da TWDA"
      assert_select "p", "Carregando sugestões..."
    end
    assert_empty queries.grep(/twda_deck_cards/)
  end

  test "LAY-81 the owner does not get the style profile frame, link or loading text on the deck page (STY-06, STY-12)" do
    deck = Deck.create!(user: @one, name: "My Deck")
    deck.deck_cards.create!(card: @action, quantity: 4)
    sign_in_as @one

    get deck_path(deck)

    assert_response :success
    assert_select "turbo-frame#style_profile", 0
    assert_select "a[href=?]", style_profile_path, 0
    assert_select "p", text: "Carregando seu estilo...", count: 0
    assert_select "h2", text: "Meu estilo", count: 0
  end

  test "LAY-81 a visitor and another user on a public deck do not get the style profile frame or link (STY-06)" do
    deck = public_deck

    get deck_path(deck)
    assert_select "turbo-frame#style_profile", 0
    assert_select "a[href=?]", style_profile_path, 0

    sign_in_as @two
    get deck_path(deck)
    assert_select "turbo-frame#style_profile", 0
    assert_select "a[href=?]", style_profile_path, 0
  end

  test "LAY-81 the deck list links to the style profile (STY-01)" do
    sign_in_as @one

    get decks_path

    assert_select "a[href=?]", style_profile_path, "Meu estilo"
  end

  test "a visitor and another user on a public deck do not get the suggestions frame (SUG-11)" do
    deck = public_deck

    get deck_path(deck)
    assert_select "turbo-frame#deck_suggestions", 0

    sign_in_as @two
    get deck_path(deck)
    assert_select "turbo-frame#deck_suggestions", 0
  end

  test "a visitor gets the same 404 for a private deck and a missing id (DECK-20)" do
    private_deck = Deck.create!(user: @one, name: "Hidden Name")

    with_production_error_pages do
      get deck_path(private_deck)
      assert_response :not_found
      private_body = response.body

      get deck_path(0)
      assert_response :not_found
      assert_equal private_body, response.body
      assert_no_match "Hidden Name", private_body
    end
  end

  test "the public page for a visitor shows no collection quantities (DECK-23)" do
    deck = public_deck
    printing = Printing.create!(card: @action, card_set: CardSet.create!(abbrev: "Jyhad", vekn_id: 1))
    CollectionItem.create!(user: @one, printing:, quantity: 7)

    get deck_path(deck)

    assert_response :success
    assert_no_match(/Jyhad|Tenho|Faltam/, response.body)
    assert_select "a[href*='comparison']", 0
  end

  test "an empty deck lists the crypt and library violations in pt-BR (DECK-10)" do
    deck = Deck.create!(user: @one, name: "Empty")
    sign_in_as @one

    get deck_path(deck)

    assert_response :success
    assert_select "li", "A cripta tem 0 cartas; o mínimo é 12."
    assert_select "li", "A biblioteca tem 0 cartas; o mínimo é 60."
    assert_select ".deck-page-header .deck-badge--legal", count: 0
    assert_select ".deck-page-header .deck-badge--illegal", "Fora da faixa legal"
    assert_select "p", "Nenhuma carta nesta seção.", 2
  end

  test "a 12-crypt, 60-library deck of one group is legal (DECK-07, DECK-08)" do
    deck = Deck.create!(user: @one, name: "Legal")
    deck.deck_cards.create!(card: @vampire, quantity: 12)
    deck.deck_cards.create!(card: @action, quantity: 60)
    sign_in_as @one

    get deck_path(deck)

    assert_select ".deck-page-header .deck-badge--legal", "Deck legal"
    assert_select ".deck-legality-messages", count: 0
  end

  test "a G2 and G4 crypt shows the group violation (DECK-09)" do
    deck = Deck.create!(user: @one, name: "Groups")
    deck.deck_cards.create!(card: vampire(id: 200_002, name: "Anson", group: "2", capacity: 8, clan: "Ventrue"), quantity: 6)
    deck.deck_cards.create!(card: vampire(id: 200_003, name: "Brujah Rebel", group: "4", capacity: 5, clan: "Brujah"), quantity: 6)
    deck.deck_cards.create!(card: @action, quantity: 60)
    sign_in_as @one

    get deck_path(deck)

    assert_select "li", "A cripta mistura os grupos 2, 4; use um único grupo ou dois grupos consecutivos."
    assert_select "li", { text: /A cripta tem/, count: 0 }
  end

  test "shows crypt and library statistics from a known setup (DECK-11, DECK-12)" do
    deck = Deck.create!(user: @one, name: "Stats")
    deck.deck_cards.create!(card: vampire(id: 200_002, name: "Anson", group: "3", capacity: 4, clan: "Ventrue"), quantity: 2)
    deck.deck_cards.create!(card: vampire(id: 200_003, name: "Brujah Rebel", group: "3", capacity: 10, clan: "Brujah"), quantity: 1)
    deck.deck_cards.create!(card: library_card(id: 100_002, name: "Blood Doll", type: "Master"), quantity: 5)
    deck.deck_cards.create!(card: library_card(id: 100_003, name: "Forced Awakening", type: "Action", discipline: [ "AUS", "Auspex" ]), quantity: 3)
    sign_in_as @one

    get deck_path(deck)

    assert_select "h2", "Estatísticas"
    assert_select ".deck-page-statistics .stat-badge", text: /Cripta:\s*3/
    assert_select ".deck-page-statistics .stat-tile", text: /Mín \/ Máx\s*4 \/ 10/
    assert_select ".deck-page-statistics .stat-tile", text: /Média\s*6,00/
    assert_select ".deck-page-statistics li", text: /\A\S Ventrue 2 cópias 66,7%\z/
    assert_select ".deck-page-statistics li", text: /\A\S Brujah 1 cópia 33,3%\z/
    assert_select ".deck-page-statistics li", text: /\AGrupo 3 3 cópias 100%\z/
    assert_select ".deck-page-statistics .stat-badge", text: /Biblioteca:\s*8/
    assert_select ".deck-page-statistics li", text: /\AMaster 5 cópias 62,5%\z/
    assert_select ".deck-page-statistics li", text: /\AAction 3 cópias 37,5%\z/
    assert_select ".deck-page-statistics li", text: /\ASem disciplina 5 cópias 62,5%\z/
    assert_select ".deck-page-statistics li", text: /\AAuspex 3 cópias 37,5%\z/
  end

  test "the deck page query count does not grow with the number of lines" do
    small = Deck.create!(user: @one, name: "Small")
    small.deck_cards.create!(card: vampire(id: 200_900, name: "Small Vampire", group: "3", capacity: 5, clan: "Small Clan"), quantity: 1)
    small.deck_cards.create!(card: library_card(id: 100_900, name: "Small Library", type: "Small Type", discipline: [ "SML", "Small" ]), quantity: 1)
    large = Deck.create!(user: @one, name: "Large")
    10.times do |i|
      large.deck_cards.create!(card: vampire(id: 210_000 + i, name: "Vampire #{i}", group: "3", capacity: 5, clan: "Clan #{i}"), quantity: 1)
      large.deck_cards.create!(card: library_card(id: 110_000 + i, name: "Library #{i}", type: "Type #{i}", discipline: [ "D#{i}", "Discipline #{i}" ]), quantity: 1)
    end
    sign_in_as @one
    get deck_path(small) # warm up the session and caches

    assert_equal query_count { get deck_path(small) }, query_count { get deck_path(large) }
  end

  test "the owner sees the edit form with the visibility radios and the page shows the controls" do
    deck = Deck.create!(user: @one, name: "My Deck")
    sign_in_as @one

    get deck_path(deck)
    assert_select "a[href=?]", edit_deck_path(deck), "Editar"
    assert_select "form[action=?] input[name='_method'][value='delete']", deck_path(deck)

    get edit_deck_path(deck)
    assert_response :success
    assert_select "h1", "Editar deck"
    assert_select "input[name='deck[name]'][value='My Deck']"
    assert_select "input[type=checkbox][name='deck[public]']", 0
    assert_select "input[type=radio][name='deck[public]']", 2
    assert_select "label", "Público"
  end

  test "LAY-18 the form offers Privado and Público with their descriptions, Privado checked (DECK-01)" do
    sign_in_as @one

    get new_deck_path

    assert_select "legend", "Visibilidade"
    assert_select "input[type=radio][name='deck[public]']", 2
    assert_select "input#deck_public_false[value=false][checked]"
    assert_select "input#deck_public_true[value=true]:not([checked])"
    assert_select "label[for=deck_public_false]", "Privado"
    assert_select "label[for=deck_public_true]", "Público"
    assert_select "#deck_visibility_private", "Visível apenas para você enquanto monta."
    assert_select "#deck_visibility_public", "Pode ser compartilhado por link direto."
    assert_select "label.text-uppercase[for=deck_name]", "Nome"
  end

  test "LAY-18 saving persists the chosen visibility for the signed-in user" do
    sign_in_as @one

    post decks_path, params: { deck: { name: "Open", public: "true" } }
    post decks_path, params: { deck: { name: "Closed", public: "false" } }

    assert_equal [ [ "Closed", false ], [ "Open", true ] ], @one.decks.order(:name).pluck(:name, :public)
  end

  test "LAY-18 a rejected name keeps the chosen visibility and creates nothing" do
    sign_in_as @one

    assert_no_difference -> { Deck.count } do
      post decks_path, params: { deck: { name: "", public: "true" } }
    end

    assert_response :unprocessable_content
    assert_select "input#deck_public_true[checked]"
    assert_select "input#deck_public_false:not([checked])"
  end

  test "LAY-20 without a choice the deck is private, another user_id is ignored and nobody else sees it" do
    sign_in_as @one

    post decks_path, params: { deck: { name: "Mine", user_id: @two.id } }

    deck = @one.decks.sole
    assert_equal [ false, @one.id ], [ deck.public, deck.user_id ]
    assert_equal 0, @two.decks.count

    delete session_path
    sign_in_as @two
    env_config = Rails.application.env_config
    previous = env_config["action_dispatch.show_detailed_exceptions"]
    env_config["action_dispatch.show_detailed_exceptions"] = false
    get deck_path(deck)

    assert_response :not_found
    assert_no_match "Mine", response.body
  ensure
    env_config["action_dispatch.show_detailed_exceptions"] = previous if env_config
  end

  test "the owner renames the deck and toggles public on and off (DECK-18, DECK-19)" do
    deck = Deck.create!(user: @one, name: "My Deck")
    sign_in_as @one

    patch deck_path(deck), params: { deck: { name: "Renamed", public: "1" } }

    assert_redirected_to deck_path(deck.reload)
    assert_equal "Deck atualizado.", flash[:notice]
    assert_equal [ "Renamed", true ], [ deck.name, deck.public ]

    patch deck_path(deck), params: { deck: { name: "Renamed", public: "0" } }

    assert_not deck.reload.public
  end

  test "update ignores user_id: the owner cannot hand the deck over (DECK-06)" do
    deck = Deck.create!(user: @one, name: "My Deck")
    sign_in_as @one

    patch deck_path(deck), params: { deck: { name: "Renamed", user_id: @two.id } }

    assert_redirected_to deck_path(deck.reload)
    assert_equal [ "Renamed", @one.id ], [ deck.name, deck.user_id ]
  end

  test "rejects an invalid name on update with 422 and keeps the stored values" do
    deck = Deck.create!(user: @one, name: "My Deck")
    sign_in_as @one

    [ "", "x" * 101, "two\nlines" ].each do |name|
      patch deck_path(deck), params: { deck: { name:, public: "1" } }

      assert_response :unprocessable_content, "name #{name.inspect}"
      assert_select "ul li", /Nome/
      assert_equal [ "My Deck", false ], [ deck.reload.name, deck.public ]
    end
  end

  test "destroy removes the deck and its lines only (DECK-04)" do
    deck = Deck.create!(user: @one, name: "My Deck")
    deck.deck_cards.create!(card: @action, quantity: 4)
    sibling = Deck.create!(user: @one, name: "Sibling")
    sibling.deck_cards.create!(card: @action, quantity: 2)
    printing = Printing.create!(card: @action, card_set: CardSet.create!(abbrev: "V5", vekn_id: 1))
    CollectionItem.create!(user: @one, printing:, quantity: 3)
    sign_in_as @one

    assert_difference -> { Deck.count } => -1, -> { DeckCard.count } => -1 do
      delete deck_path(deck)
    end

    assert_redirected_to decks_path
    assert_equal "Deck removido.", flash[:notice]
    assert_equal [ sibling ], @one.decks.to_a
    assert_equal 2, sibling.deck_cards.sole.quantity
    assert_equal 3, @one.collection_items.sole.quantity
  end

  test "destroy also removes the origin of that deck only (USA-47)" do
    deck, sibling = %w[Copy Sibling].map { Deck.create!(user: @one, name: _1) }
    origin, other = [ deck, sibling ].map do |owner|
      Deck::TwdaOrigin.create!(deck: owner, twda_external_id: "10009", twda_name: "4 Tupdog",
                               unrecognized_cards: 1, unrecognized_copies: 1)
    end
    sign_in_as @one

    assert_difference -> { Deck::TwdaOrigin.count } => -1 do
      delete deck_path(deck)
    end

    assert_redirected_to decks_path
    assert_not Deck::TwdaOrigin.exists?(origin.id)
    assert Deck::TwdaOrigin.exists?(other.id)
  end

  test "another user cannot edit, update or destroy a deck, private or public (DECK-06)" do
    [ false, true ].each do |visibility|
      deck = Deck.create!(user: @one, name: "Theirs #{visibility}", public: visibility)
      deck.deck_cards.create!(card: @action, quantity: 4)
      sign_in_as @two

      get edit_deck_path(deck)
      assert_response :not_found
      assert_select "a[href=?]", card_path(@action), 0

      assert_no_difference -> { Deck.count } do
        patch deck_path(deck), params: { deck: { name: "Hijacked", public: !visibility } }
        assert_response :not_found
        delete deck_path(deck)
        assert_response :not_found
      end

      deck.reload
      assert_equal [ "Theirs #{visibility}", visibility, 1 ], [ deck.name, deck.public, deck.deck_cards.count ]
    end
  end

  test "without a session edit, update and destroy redirect to sign-in and change nothing (DECK-05)" do
    deck = Deck.create!(user: @one, name: "My Deck")

    get edit_deck_path(deck)
    assert_redirected_to new_session_path

    patch deck_path(deck), params: { deck: { name: "Hijacked", public: "1" } }
    assert_redirected_to new_session_path

    assert_no_difference -> { Deck.count } do
      delete deck_path(deck)
    end
    assert_redirected_to new_session_path
    assert_equal [ "My Deck", false ], [ deck.reload.name, deck.public ]
  end

  test "LAY-38 the deck statistics draw the svgs of the library types and disciplines" do
    deck = Deck.create!(user: @one, name: "Icons")
    deck.deck_cards.create!(card: library_card(id: 100_003, name: "Forced Awakening", type: "Action", discipline: [ "aus", "Auspex" ]), quantity: 3)
    deck.deck_cards.create!(card: library_card(id: 100_002, name: "Blood Doll", type: "Master"), quantity: 5)
    sign_in_as @one

    get deck_path(deck)

    { "Action 3 cópias 37,5%" => "icon/action", "Master 5 cópias 62,5%" => "icon/master", "Auspex 3 cópias 37,5%" => "disc/inf/aus" }.each do |text, file|
      assert_select ".deck-page-statistics li", text: text do
        assert_select "svg[data-krcg=?][aria-hidden=true]", file, 1
      end
    end
    assert_select ".deck-page-statistics li", text: "Sem disciplina 5 cópias 62,5%" do
      assert_select "svg", 0
    end
  end

  test "LAY-14 the total card is highlighted and a fully legal list shows the legality in the success colour" do
    deck = Deck.create!(user: @one, name: "Legal")
    deck.deck_cards.create!(card: @vampire, quantity: 12)
    deck.deck_cards.create!(card: @action, quantity: 60)
    sign_in_as @one

    get decks_path

    assert_select ".deck-metric.deck-metric--accent dt", "Total de decks"
    assert_select ".deck-metric.deck-metric--legal dt", "Legalidade"

    deck.deck_cards.destroy_all
    get decks_path

    assert_select ".deck-metric--legal", 0
  end

  test "LAY-17 the back link carries a chevron and the name field is the large one" do
    sign_in_as @one

    get new_deck_path

    assert_select "a.deck-back[href=?] > svg.icon-chevron-left", decks_path
    assert_select "input.form-control.form-control-lg[name='deck[name]']"
  end

  def header_deck(public: false)
    deck = Deck.create!(user: @one, name: "Header Deck", public:)
    deck.deck_cards.create!(card: @vampire, quantity: 2)
    deck.deck_cards.create!(card: vampire(id: 200_020, name: "Brujah Rebel", group: "4", capacity: 5, clan: "Brujah"), quantity: 5)
    deck.deck_cards.create!(card: @action, quantity: 4)
    deck
  end

  test "LAY-59 the header shows the name, the badges and the line of clans by copies, groups and totals" do
    deck = header_deck(public: true)
    sign_in_as @one

    get deck_path(deck)

    assert_select ".deck-page-header h1", "Header Deck"
    assert_select ".deck-page-header .deck-badge--visibility", "Deck público"
    assert_select ".deck-page-header .deck-badge--illegal", "Fora da faixa legal"
    assert_select ".deck-page-summary", "Clã Brujah · Grupos 3–4 · Cripta 7 · Biblioteca 4"
    assert_select ".deck-legality-messages li", "A cripta tem 7 cartas; o mínimo é 12."
    assert_select ".deck-page-hint", "Ajuste quantidades inline ou adicione cartas sugeridas pela TWDA"
    assert_select "a.deck-back[href=?]", decks_path, text: "Voltar aos decks"
  end

  test "LAY-59 a single group reads Grupo N, a private deck says so, and a legal deck has no messages" do
    deck = Deck.create!(user: @one, name: "Legal")
    deck.deck_cards.create!(card: @vampire, quantity: 12)
    deck.deck_cards.create!(card: @action, quantity: 60)
    sign_in_as @one

    get deck_path(deck)

    assert_select ".deck-page-header .deck-badge--visibility", "Deck privado"
    assert_select ".deck-page-header .deck-badge--legal", "Deck legal"
    assert_select ".deck-page-summary", "Grupo 3 · Cripta 12 · Biblioteca 60"
    assert_select ".deck-page-summary", { text: /Grupos/, count: 0 }
  end

  test "LAY-107 the lock is only on the private badge, the check only on the legal one, and the public and illegal ones have no icon" do
    deck = Deck.create!(user: @one, name: "Legal")
    deck.deck_cards.create!(card: @vampire, quantity: 12)
    deck.deck_cards.create!(card: @action, quantity: 60)
    sign_in_as @one

    get deck_path(deck)
    assert_select ".deck-badge--visibility > svg.icon-lock[aria-hidden=true]", 1
    assert_select ".deck-badge--legal > svg.icon-check-lg[aria-hidden=true]", 1

    deck.update!(public: true)
    get deck_path(deck)
    assert_select ".deck-badge--visibility svg", 0

    deck.deck_cards.destroy_all
    get deck_path(deck)
    assert_select ".deck-badge--illegal", "Fora da faixa legal"
    assert_select ".deck-badge--illegal svg, .deck-badge--legal", 0
  end

  test "LAY-107 the clans of the summary are in strong and the owner's note is only for the owner" do
    deck = header_deck(public: true)
    sign_in_as @one

    get deck_path(deck)
    assert_select ".deck-page-summary strong", "Brujah"
    assert_select ".deck-page-heading > .deck-page-hint", 1

    delete session_path
    get deck_path(deck)
    assert_select ".deck-page-summary strong", "Brujah"
    assert_select ".deck-page-hint", 0
  end

  test "LAY-59 a deck without cards omits the summary line and the parts without data" do
    deck = Deck.create!(user: @one, name: "Empty")
    deck.deck_cards.create!(card: @action, quantity: 3)
    sign_in_as @one

    get deck_path(deck)
    assert_select ".deck-page-summary", "Biblioteca 3"

    deck.deck_cards.destroy_all
    get deck_path(deck)
    assert_select ".deck-page-summary", count: 0
  end

  test "LAY-60 the owner has the whole action bar with Remover deck apart on the right" do
    deck = header_deck
    sign_in_as @one

    get deck_path(deck)

    assert_equal [ "Exportar texto", "Simular", "Comparar com minha coleção", "Editar", "Importar texto", "Remover deck" ],
                 css_select(".deck-page-actions .btn").map { _1.text.squish }
    assert_select ".deck-page-actions a[href=?]", deck_export_path(deck, format: :txt)
    assert_select ".deck-page-actions a[href=?]", deck_comparison_path(deck)
    assert_select ".deck-page-actions a[href=?]", edit_deck_path(deck)
    assert_select ".deck-page-actions a[href=?]", new_deck_import_path(deck)
    assert_select ".deck-page-actions > button.ms-auto.btn-danger[data-bs-target='#delete-deck-modal']"
  end

  test "LAY-60 another signed-in user has export and comparison only, and a visitor export only" do
    deck = header_deck(public: true)

    get deck_path(deck)
    assert_equal [ "Exportar texto" ], css_select(".deck-page-actions .btn").map { _1.text.squish }
    assert_select ".deck-page-hint", count: 0

    sign_in_as @two
    get deck_path(deck)
    assert_equal [ "Exportar texto", "Simular", "Comparar com minha coleção" ], css_select(".deck-page-actions .btn").map { _1.text.squish }
    assert_select "a[href=?]", edit_deck_path(deck), 0
    assert_select "form[method=post][action=?]", deck_path(deck), 0
  end

  test "LAY-61 the owner's Remover deck opens a modal with the title, the escaped name, Cancelar and the one DELETE form" do
    deck = Deck.create!(user: @one, name: "<b>Bad</b> & Deck")
    sign_in_as @one

    get deck_path(deck)

    assert_select "button[data-bs-toggle=modal][data-bs-target='#delete-deck-modal']", text: "Remover deck"
    assert_select "#delete-deck-modal.modal[tabindex='-1'][aria-labelledby='delete-deck-modal-title']" do
      assert_select "#delete-deck-modal-title", "Remover este deck?"
      assert_select ".modal-body p", "A ação excluirá permanentemente <b>Bad</b> & Deck e todas as suas cartas vinculadas."
      assert_select ".modal-body p strong", "<b>Bad</b> & Deck"
      assert_select ".modal-body b", count: 0
      assert_select "button[data-bs-dismiss=modal]", text: "Cancelar"
      assert_select "form[method=post][action=?]", deck_path(deck), 1
      assert_select "form[action=?] input[name=_method][value=delete]", deck_path(deck)
      assert_select "form[action=?] button", deck_path(deck), text: "Confirmar remoção"
    end
    assert_select "form[method=post][action=?]", deck_path(deck), 1
    assert_select "[data-turbo-confirm]", text: /Remover este deck/, count: 0
  end

  test "LAY-108 the modal title has the trash tile on its left" do
    deck = Deck.create!(user: @one, name: "Doomed")
    sign_in_as @one

    get deck_path(deck)

    assert_select "#delete-deck-modal .deck-delete-heading > .deck-tile:first-child svg.icon-trash", 1
    assert_select "#delete-deck-modal .deck-delete-heading > .deck-tile + h2#delete-deck-modal-title", "Remover este deck?"
  end

  test "LAY-61 Confirmar remoção sends the DELETE and goes to the list with the notice, and a visitor or another user has no modal" do
    deck = Deck.create!(user: @one, name: "Doomed", public: true)

    get deck_path(deck)
    assert_select "#delete-deck-modal", count: 0
    assert_select "[data-bs-toggle=modal]", count: 0
    sign_in_as @two
    get deck_path(deck)
    assert_select "#delete-deck-modal", count: 0

    delete session_path
    sign_in_as @one
    assert_difference "Deck.count", -1 do
      delete deck_path(deck)
    end
    assert_redirected_to decks_path
    assert_equal "Deck removido.", flash[:notice]
  end

  def lists_deck
    deck = Deck.create!(user: @one, name: "Lists", public: true)
    anson = vampire(id: 200_030, name: "Anson", group: "3", capacity: 8, clan: "Ventrue", advanced: true)
    anson.card_disciplines.create!(discipline: Discipline.find_or_create_by!(abbrev: "dom", name: "Dominate"), level: "superior")
    deck.deck_cards.create!(card: anson, quantity: 3)
    deck.deck_cards.create!(card: vampire(id: 200_031, name: "Brujah Rebel", group: "4", capacity: 5, clan: "Brujah"), quantity: 2)
    both = library_card(id: 100_030, name: "Both Types", type: "Action")
    both.update!(card_type: "Action/Combat")
    both.card_card_types.create!(card_type: CardType.find_or_create_by!(name: "Combat"))
    deck.deck_cards.create!(card: both, quantity: 4)
    deck.deck_cards.create!(card: library_card(id: 100_031, name: "Blood Doll", type: "Master"), quantity: 6)
    deck
  end

  def crypt_line(name) = css_select("section[aria-labelledby=deck-crypt] li.deck-line").find { _1.at_css(".deck-line-name").text.strip == name }

  test "LAY-62 a crypt line shows the quantity, the card link with the advanced mark, the capacity, group, clan and disciplines" do
    deck = lists_deck
    sign_in_as @one

    get deck_path(deck)

    anson = crypt_line("Anson")
    assert_equal "3", anson.at_css("input[type=number][name='deck_card[quantity]']")["value"]
    assert_equal card_path(Card.find(200_030)), anson.at_css(".deck-line-name a")["href"]
    assert_equal "Avançada", anson.at_css("em").text
    assert_equal "Cap. 8", anson.at_css(".deck-line-capacity").text.squish
    assert_equal "G3", anson.at_css(".deck-line-group").text
    assert_equal "Ventrue", anson.at_css(".deck-line-clan").text
    assert_equal "Dominate superior", anson.at_css(".deck-line-disciplines svg[data-krcg='disc/sup/dom']")["aria-label"]
    assert_nil crypt_line("Brujah Rebel").at_css("em")
  end

  test "LAY-62 the library groups each card once under its first type, with the group's copies and share" do
    deck = lists_deck
    sign_in_as @one

    get deck_path(deck)

    titles = css_select("section[aria-labelledby=deck-library] .deck-detail-group").map { _1.text.squish }
    assert_equal [ "Master [6] 60% da biblioteca", "Action [4] 40% da biblioteca" ], titles
    assert_select "section[aria-labelledby=deck-library] li.deck-line", 2
    assert_select "section[aria-labelledby=deck-library] li.deck-line a", text: "Both Types", count: 1
    assert_select "section[aria-labelledby=deck-library] .deck-detail-box:last-child li.deck-line .deck-detail-type", text: "Combat"
  end

  test "LAY-131 and LAY-132 a visitor, another user and the owner get the three modes of the deck" do
    deck = lists_deck
    labels = [ "Agrupada por Tipo", "Lista Única Original", "Faixas Ilustradas (VTES)" ]

    get deck_path(deck, view: "flat", type: "Action")
    assert_response :success
    assert_equal labels, css_select("label[for^=deck-view-]").map { _1.text.squish }
    assert_select "input[name=view][value=flat][checked][form=deck-filter]"
    assert_select "input[name=type][value=Action][checked]"
    assert_select ".deck-detail.deck-detail--flat"
    assert_select "section[aria-labelledby=deck-library] .deck-detail-boxes", 0
    assert_select "section[aria-labelledby=deck-library] li.deck-line", 1
    assert_select "section[aria-labelledby=deck-library] button.deck-card-preview-toggle", minimum: 1

    get deck_path(deck, view: "banner")
    assert_select ".deck-detail.deck-detail--banner"
    assert_select "section[aria-labelledby=deck-library] .deck-detail-box", minimum: 1

    [ "tactical", "nope" ].each do |value|
      get deck_path(deck, view: value)
      assert_select ".deck-detail.deck-detail--grouped"
      assert_select "input[name=view][value=grouped][checked]"
    end

    sign_in_as @two
    get deck_path(deck, view: "banner")
    assert_select "input[name=view][value=banner][checked]"

    sign_in_as @one
    get deck_path(deck)
    assert_equal labels, css_select("label[for^=deck-view-]").map { _1.text.squish }
    assert_select "input[name=view][value=grouped][checked]"
  end

  test "LAY-129 the deck pills and groups follow the fixed order, whatever the copies" do
    deck = lists_deck
    deck.deck_cards.find_by!(card_id: 100_031).update!(quantity: 1)

    get deck_path(deck)

    assert_equal [ "Master [1]", "Action [4]" ], css_select("section[aria-labelledby=deck-library] .deck-detail-group").map { _1.text.squish[/\A\w+ \[\d+\]/] }
    assert_equal %w[Todos Master Action Combat], css_select("section[aria-labelledby=deck-library] .deck-detail-choices label").map { _1.text.split.first }
  end

  test "LAY-126 the deck library uses the shared group and line markup for the owner and for a visitor, the owner's line only adding the controls" do
    deck = lists_deck
    group = "section.deck-detail-section--library > .deck-detail-boxes > .deck-detail-box > h3.deck-detail-group + ul.deck-detail-list > li.deck-line"

    get deck_path(deck)
    assert_select group, minimum: 1
    assert_select "section.deck-detail-section--library li.deck-line--owner", 0

    sign_in_as @one
    get deck_path(deck)
    assert_select group, minimum: 1
    assert_select "section.deck-detail-section--library li.deck-line--owner .deck-line-controls", minimum: 1
  end

  test "LAY-62 a visitor sees the quantity as Nx and no control, an owner the controls instead" do
    deck = lists_deck

    get deck_path(deck)

    assert_equal [ "3x", "2x" ], css_select("section[aria-labelledby=deck-crypt] .deck-line-count").map { _1.text.strip }.sort.reverse
    assert_select "li.deck-line input, li.deck-line form, li.deck-line .deck-line-controls", 0
    assert_select "li.deck-line .deck-line-count", 4
  end

  test "LAY-103 the owner's crypt line reads the name first, then the capacity and the group, clan and disciplines, and the controls last" do
    deck = lists_deck
    sign_in_as @one

    get deck_path(deck)

    anson = crypt_line("Anson")
    assert_includes anson["class"].split, "deck-line--owner"
    assert_equal %w[deck-line-name deck-line-capacity deck-line-meta deck-line-controls],
                 anson.css(".deck-line-name, .deck-line-capacity, .deck-line-meta, .deck-line-controls").map { _1["class"].split.first }
    assert_equal "deck-line-controls", anson.element_children.last["class"]
    assert_equal %w[deck-line-disciplines deck-line-group deck-line-clan], anson.at_css(".deck-line-meta").element_children.map { _1["class"] }
    assert_empty anson.css(".deck-line-count")
  end

  test "LAY-103 and LAY-104 a visitor's line keeps the Nx count first and no owner arrangement" do
    deck = lists_deck

    get deck_path(deck)

    assert_empty css_select("li.deck-line--owner")
    css_select("li.deck-line").each do |line|
      assert_equal "deck-line-count", line.element_children.first["class"].split.first
    end
  end

  test "LAY-104 the owner's library line is the name and then the controls, with no count" do
    deck = lists_deck
    sign_in_as @one

    get deck_path(deck)

    lines = css_select("section[aria-labelledby=deck-library] li.deck-line")
    assert_equal 2, lines.size
    lines.each do |line|
      assert_includes line["class"].split, "deck-line--owner"
      assert_equal %w[deck-line-name deck-line-controls], line.element_children.map { _1["class"].split.first } - %w[deck-line-icon badge deck-line-types]
      assert_empty line.css(".deck-line-count")
      assert_empty line.css(".deck-line-types").flat_map { _1.element_children.reject { |badge| badge["class"].split.include?("badge") } }
    end
  end

  test "LAY-105 the quantity adjust is one group of the decrease, the editable field and the increase, with labels and limits" do
    deck = lists_deck
    sign_in_as @one

    get deck_path(deck)

    stepper = crypt_line("Anson").at_css(".deck-line-controls > .deck-line-stepper[role=group]")
    assert_equal "Quantidade", stepper["aria-label"]
    assert_equal [ "Diminuir quantidade", "Quantidade", "Aumentar quantidade" ],
                 stepper.css("button[aria-label], input[aria-label]").map { _1["aria-label"] }
    field = stepper.at_css("input[type=number][name='deck_card[quantity]']")
    assert_equal %w[1 999 3], [ field["min"], field["max"], field["value"] ]
    assert_nil field["readonly"]
    assert_equal 2, stepper.css("form.button_to").size
    assert_empty stepper.css(".btn-danger")
    assert_equal 1, crypt_line("Anson").css(".deck-line-controls > form.button_to .btn-danger").size
  end

  test "LAY-65 the crypt shows the description of unique vampires, groups and clans and the Total, capacity and base disciplines" do
    deck = lists_deck
    sign_in_as @one

    get deck_path(deck)

    assert_select "section[aria-labelledby=deck-crypt] .deck-detail-description", "2 vampiros únicos · Grupos G3 / G4 · Ventrue, Brujah"
    summary = css_select("section[aria-labelledby=deck-crypt] .deck-detail-section-summary .card-attribute").to_h { [ _1.at_css("dt").text, _1.at_css("dd").text.squish ] }
    assert_equal [ "Total", "Capacidade Média", "Disciplinas Base" ], summary.keys
    assert_equal "5 cartas2 únicas · 40%", summary["Total"]
    assert_equal "6,80Min 5 · Máx 8", summary["Capacidade Média"]
    assert_match(/Dominate|DOM/, summary["Disciplinas Base"])
  end

  test "LAY-66 the library shows the description, the three summaries and the distribution with a pill per type" do
    deck = lists_deck
    sign_in_as @one

    get deck_path(deck)

    assert_select "section[aria-labelledby=deck-library] .deck-detail-description", "10 cópias totais · 2 cartas distintas · 3 categorias"
    summary = css_select("section[aria-labelledby=deck-library] .deck-detail-section-summary .card-attribute").map { _1.at_css("dt").text }
    assert_equal [ "Composição", "Foco Principal", "Suporte & Economia" ], summary
    assert_select "section[aria-labelledby=deck-library] .deck-detail-distribution svg.deck-detail-bar rect", 3
    assert_equal [ "Todos", "Master", "Action", "Combat" ], css_select("label[for^=deck-type-]").map { _1.text.squish.split.first }
    assert_select "input[type=radio][name=type][form=deck-filter]", 4
    assert_select "input#deck-type-all[checked]"
  end

  test "LAY-66 ?type= narrows the library only for that request, an unknown type empties it, and the form is the deck's own" do
    deck = lists_deck
    sign_in_as @one

    get deck_path(deck, type: "Master")
    assert_select "input#deck-type-master[checked]"
    assert_select "section[aria-labelledby=deck-library] li.deck-line", 1
    assert_select "section[aria-labelledby=deck-library] li.deck-line a", "Blood Doll"
    assert_select "section[aria-labelledby=deck-crypt] li.deck-line", 2
    assert_select "form#deck-filter[method=get][action=?]", deck_path(deck)

    get deck_path(deck)
    assert_select "section[aria-labelledby=deck-library] li.deck-line", 2
    assert_select "input#deck-type-all[checked]"

    get deck_path(deck, type: "Nope")
    assert_response :success
    assert_select "section[aria-labelledby=deck-library] .deck-detail-empty", "Nenhuma carta encontrada."
    assert_select "section[aria-labelledby=deck-library] .deck-detail-distribution"
  end

  test "LAY-66 the 422 of a line keeps the filter form at the address of the deck, not of the write" do
    deck = lists_deck
    sign_in_as @one

    patch deck_card_path(deck, deck.deck_cards.first), params: { deck_card: { quantity: 0 } }

    assert_response :unprocessable_content
    assert_select "form#deck-filter[method=get][action=?]", deck_path(deck)
    assert_select "section[aria-labelledby=deck-library] .deck-detail-distribution"
  end

  test "LAY-67 the statistics keep every value they showed, in a card of the page, with the overlap note" do
    deck = Deck.create!(user: @one, name: "Stats")
    deck.deck_cards.create!(card: vampire(id: 200_002, name: "Anson", group: "3", capacity: 4, clan: "Ventrue"), quantity: 2)
    deck.deck_cards.create!(card: vampire(id: 200_003, name: "Brujah Rebel", group: "3", capacity: 10, clan: "Brujah"), quantity: 1)
    deck.deck_cards.create!(card: library_card(id: 100_002, name: "Blood Doll", type: "Master"), quantity: 5)
    deck.deck_cards.create!(card: library_card(id: 100_003, name: "Forced Awakening", type: "Action", discipline: [ "AUS", "Auspex" ]), quantity: 3)
    sign_in_as @one

    get deck_path(deck)

    assert_select ".deck-page-statistics.card h2", "Estatísticas"
    totals = css_select(".deck-page-statistics .stat-badge").map { _1.text.squish } +
             css_select(".deck-page-statistics .stat-tile").map { [ _1.at_css("dt").text.squish, _1.at_css("dd").text.squish ] }
    assert_equal [ "Cripta: 3", "Biblioteca: 8", [ "Mín / Máx", "4 / 10" ], [ "Média", "6,00" ], [ "Tipo dominante", "Master 5 · 62,5%" ], [ "Disciplina líder", "Auspex 3 · 37,5%" ] ], totals
    values = css_select(".deck-page-statistics li").map { _1.text.squish }
    assert_equal [ "#{CardsHelper::CLAN_ICONS["Ventrue"]} Ventrue 2 cópias 66,7%", "#{CardsHelper::CLAN_ICONS["Brujah"]} Brujah 1 cópia 33,3%", "Grupo 3 3 cópias 100%",
                   "Master 5 cópias 62,5%", "Action 3 cópias 37,5%", "Sem disciplina 5 cópias 62,5%", "Auspex 3 cópias 37,5%" ], values
    assert_select ".deck-page-statistics small", "Uma carta com mais de um clã, tipo ou disciplina conta em cada um; a soma pode passar de 100%."
  end

  test "LAY-80 the statistics draw one bar per dimension, with no control in them" do
    deck = Deck.create!(user: @one, name: "Stats")
    deck.deck_cards.create!(card: vampire(id: 200_002, name: "Anson", group: "3", capacity: 4, clan: "Ventrue"), quantity: 2)
    deck.deck_cards.create!(card: library_card(id: 100_003, name: "Forced Awakening", type: "Action", discipline: [ "AUS", "Auspex" ]), quantity: 3)
    sign_in_as @one

    get deck_path(deck)

    assert_select ".deck-page-statistics .deck-detail-distribution svg.deck-detail-bar", 4
    assert_equal [ "Cartas por clã", "Cartas por grupo", "Cartas por tipo", "Cartas por disciplina" ], css_select(".deck-page-statistics h4").map { _1.text.squish }
    assert_select ".deck-page-statistics input, .deck-page-statistics button, .deck-page-statistics a, .deck-page-statistics label", 0
    assert_select ".deck-page-statistics li .icon--clan", 1
    assert_select ".deck-page-statistics li .deck-distribution-swatch", 4
  end

  test "LAY-80 a visitor sees the statistics of a public deck and a deck without capacity says Não informada" do
    deck = Deck.create!(user: @one, name: "Visible", public: true)
    deck.deck_cards.create!(card: vampire(id: 200_002, name: "Nameless", group: "3", capacity: nil, clan: "Ventrue"), quantity: 1)

    get deck_path(deck)

    assert_select ".deck-page-statistics h2", "Estatísticas"
    assert_select ".deck-page-statistics .stat-tile", text: /Mín \/ Máx\s*Não informada/
    assert_select ".deck-page-statistics .stat-tile", text: /Média\s*Não informada/
    assert_select ".deck-page-statistics li", text: /\A\S Ventrue 1 cópia 100%\z/
  end

  test "LAY-80 an empty deck shows Nenhuma in each dimension and no bar in the statistics" do
    deck = Deck.create!(user: @one, name: "Empty")
    sign_in_as @one

    get deck_path(deck)

    assert_select ".deck-page-statistics .deck-distribution-empty", text: "Nenhuma", count: 4
    assert_select ".deck-page-statistics svg.deck-detail-bar", 0
  end

  test "LAY-83 the statistics escape the names of the buckets and a card of two types counts in both" do
    deck = Deck.create!(user: @one, name: "Escape")
    deck.deck_cards.create!(card: vampire(id: 200_002, name: "Anson", group: "3", capacity: 4, clan: "<b>Odd</b> Clan"), quantity: 2)
    both = library_card(id: 100_004, name: "Both", type: "Action")
    both.card_card_types.create!(card_type: CardType.find_or_create_by!(name: "Combat"))
    deck.deck_cards.create!(card: both, quantity: 4)
    sign_in_as @one

    get deck_path(deck)

    assert_select ".deck-page-statistics li b", 0
    assert_select ".deck-page-statistics li", text: /\A<b>Odd<\/b> Clan 2 cópias 100%\z/
    assert_select ".deck-page-statistics li", text: /\AAction 4 cópias 100%\z/
    assert_select ".deck-page-statistics li", text: /\ACombat 4 cópias 100%\z/
  end

  def stats_deck(user = @one)
    deck = Deck.create!(user:, name: "Stats")
    deck.deck_cards.create!(card: vampire(id: 200_002, name: "Anson", group: "3", capacity: 4, clan: "Ventrue"), quantity: 2)
    deck.deck_cards.create!(card: vampire(id: 200_003, name: "Brujah Rebel", group: "4", capacity: 10, clan: "Brujah"), quantity: 1)
    deck.deck_cards.create!(card: library_card(id: 100_002, name: "Blood Doll", type: "Master"), quantity: 5)
    deck.deck_cards.create!(card: library_card(id: 100_003, name: "Forced Awakening", type: "Action", discipline: [ "AUS", "Auspex" ]), quantity: 3)
    deck
  end

  test "LAY-94 the statistics have the description and two boxes with the total in a badge and no bracket" do
    deck = stats_deck
    sign_in_as @one

    get deck_path(deck)

    assert_select ".deck-page-statistics h2", "Estatísticas"
    assert_select ".deck-page-statistics .deck-statistics-header > p", text: "Distribuição calculada a partir das cartas atuais do deck"
    assert_select ".deck-page-statistics .deck-statistics-columns > section.stat-box", 2
    assert_select ".deck-page-statistics section.stat-box h3", text: "Cripta"
    assert_select ".deck-page-statistics section.stat-box h3", text: "Biblioteca"
    assert_equal [ "Cripta: 3", "Biblioteca: 8" ], css_select(".deck-page-statistics .stat-badge").map { _1.text.squish }
    assert_no_match(/\[\d+\]/, css_select(".deck-page-statistics").text)
    assert_select ".deck-page-statistics .stat-tile dt", text: "Total", count: 0
    assert_select "h2#deck-crypt", "Cripta [3]"
    assert_select "h2#deck-library", "Biblioteca [8]"
  end

  test "LAY-109 the statistics description takes the context's secondary ink, not the Bootstrap utility" do
    deck = stats_deck
    sign_in_as @one

    get deck_path(deck)

    assert_select ".deck-page-statistics p.deck-detail-description", text: "Distribuição calculada a partir das cartas atuais do deck"
    assert_select ".text-secondary", count: 0
  end

  test "LAY-118 the statistics have a header with a rule under it, a note with a rule over it and the legal range as a reference" do
    deck = stats_deck
    sign_in_as @one

    get deck_path(deck)

    assert_select ".deck-page-statistics > .card-body > header.deck-statistics-header > h2.deck-statistics-title", "Estatísticas"
    assert_select ".deck-page-statistics header.deck-statistics-header > p.deck-detail-description"
    assert_select ".deck-page-statistics .deck-statistics-columns + p.deck-statistics-note > small",
                  "Uma carta com mais de um clã, tipo ou disciplina conta em cada um; a soma pode passar de 100%."
    assert_select ".deck-page-statistics .stat-box-aside > .stat-box-legal", "Faixa legal 60–90"
    assert_select ".deck-page-statistics .stat-box-legal", 1
    assert_no_match(/passar do total/, css_select(".deck-page-statistics").text)
  end

  test "LAY-117 no legend item of the statistics is a control and the shares carry no bracket in the markup" do
    deck = stats_deck
    sign_in_as @one

    get deck_path(deck)

    %w[a button input select [tabindex]].each { assert_select ".deck-page-statistics .stat-box .deck-distribution-legend #{_1}", 0 }
    assert_select ".deck-page-statistics .stat-box .deck-distribution-item .deck-detail-share", minimum: 4
    css_select(".deck-page-statistics .deck-detail-share").each { assert_no_match(/[()]/, _1.text) }
  end

  test "LAY-95 the crypt shows groups, min and max and average, and the library the legal range and the leaders" do
    deck = stats_deck
    sign_in_as @one

    get deck_path(deck)

    assert_select ".deck-page-statistics .stat-box-aside", text: "Grupos 3–4"
    assert_select ".deck-page-statistics .stat-box-aside", text: "Faixa legal 60–90"
    tiles = css_select(".deck-page-statistics .stat-tile").to_h { [ _1.at_css("dt").text.squish, _1.at_css("dd").text.squish ] }
    assert_equal({ "Mín / Máx" => "4 / 10", "Média" => "6,00", "Tipo dominante" => "Master 5 · 62,5%", "Disciplina líder" => "Auspex 3 · 37,5%" }, tiles)
    assert_select ".deck-page-statistics .stat-tile--accent dt", text: "Tipo dominante"
  end

  test "LAY-95 a deck with one group says Grupo, an empty one has no leader and the capacity is Não informada" do
    deck = Deck.create!(user: @one, name: "One")
    deck.deck_cards.create!(card: vampire(id: 200_002, name: "Nameless", group: "3", capacity: nil, clan: "Ventrue"), quantity: 1)
    deck.deck_cards.create!(card: library_card(id: 100_002, name: "Blood Doll", type: "Master"), quantity: 2)
    sign_in_as @one

    get deck_path(deck)

    assert_select ".deck-page-statistics .stat-box-aside", text: "Grupo 3"
    assert_select ".deck-page-statistics .stat-tile", text: /Mín \/ Máx\s*Não informada/
    assert_select ".deck-page-statistics .stat-tile", text: /Tipo dominante\s*Master 2 · 100%/
    assert_select ".deck-page-statistics .stat-tile dt", text: "Disciplina líder", count: 0

    empty = Deck.create!(user: @one, name: "Empty")
    get deck_path(empty)

    assert_select ".deck-page-statistics .stat-box-aside", text: /Grupo/, count: 0
    assert_select ".deck-page-statistics .stat-box-aside", text: "Faixa legal 60–90"
    assert_select ".deck-page-statistics .stat-tile dt", text: /Tipo dominante|Disciplina líder/, count: 0
  end

  test "LAY-95 Sem disciplina comes first and is never the leading discipline" do
    deck = Deck.create!(user: @one, name: "None")
    deck.deck_cards.create!(card: library_card(id: 100_002, name: "Blood Doll", type: "Master"), quantity: 5)
    deck.deck_cards.create!(card: library_card(id: 100_003, name: "Forced Awakening", type: "Action", discipline: [ "AUS", "Auspex" ]), quantity: 3)
    sign_in_as @one

    get deck_path(deck)

    assert_equal "Sem disciplina 5 cópias 62,5%", css_select(".deck-page-statistics .deck-detail-distribution").last.css("li").first.text.squish
    assert_select ".deck-page-statistics .stat-tile", text: /Disciplina líder\s*Auspex 3 · 37,5%/
    assert_select ".deck-page-statistics .stat-tile", text: /Disciplina líder\s*Sem disciplina/, count: 0
  end

  test "LAY-96 each distribution shows its occurrences and the share past 100%, and the filtering box has no note" do
    deck = Deck.create!(user: @one, name: "Both")
    both = library_card(id: 100_004, name: "Both", type: "Action")
    both.card_card_types.create!(card_type: CardType.find_or_create_by!(name: "Combat"))
    deck.deck_cards.create!(card: both, quantity: 4)
    deck.deck_cards.create!(card: library_card(id: 100_002, name: "Blood Doll", type: "Master"), quantity: 4)
    sign_in_as @one

    get deck_path(deck)

    notes = css_select(".deck-page-statistics .deck-distribution-note").map { _1.text.squish }
    assert_includes notes, "12 ocorrências · 150%"
    assert_includes notes, "8 ocorrências · 100%"
    assert_select ".deck-page-statistics .deck-distribution-heading h4", text: "Cartas por tipo"
    assert_select "section[aria-labelledby=deck-library] .deck-distribution-note", 0
  end

  test "LAY-62 an empty deck shows both sections empty, without summaries or distribution" do
    deck = Deck.create!(user: @one, name: "Empty")
    sign_in_as @one

    get deck_path(deck)

    assert_select "h2#deck-crypt", "Cripta [0]"
    assert_select "h2#deck-library", "Biblioteca [0]"
    assert_select ".deck-detail-empty", text: "Nenhuma carta nesta seção.", count: 2
    assert_select ".deck-detail-section-summary, .deck-detail-distribution", 0
  end

  test "LAY-79 the page is one centred column: header, crypt, library, statistics, then the suggestions, on the lean frame" do
    deck = public_deck
    sign_in_as @one

    get deck_path(deck)

    assert_response :success
    assert_select "body[data-page-frame=lean]"
    assert_select "nav[aria-label=?]", "Trilha"
    assert_select ".deck-page > section.deck-detail-section.deck-detail-section--crypt h2#deck-crypt"
    assert_select ".deck-page > section.deck-detail-section.deck-detail-section--library h2#deck-library"
    assert_select ".deck-page [class*=col-lg-], .deck-page-lists", 0
    order = [ "deck-page-header", 'id="deck-crypt"', 'id="deck-library"', "deck-page-statistics", 'id="deck_suggestions"' ].map { response.body.index(_1) }
    assert_not_includes order, nil
    assert_equal order.sort, order
  end

  test "LAY-79 a visitor sees the same column without the suggestions" do
    get deck_path(public_deck)

    assert_select "body[data-page-frame=lean]"
    assert_select ".deck-page [class*=col-lg-]", 0
    assert_select "turbo-frame#deck_suggestions", 0
  end

  test "LAY-84 Remover deck carries the trash icon" do
    sign_in_as @one

    get deck_path(header_deck)

    assert_select ".deck-page-actions > button.btn-danger[data-bs-target='#delete-deck-modal'] > svg.icon-trash"
  end

  test "LAY-73 a visitor and another user see no suggestions, no style and no line controls on a public deck" do
    deck = public_deck

    [ nil, @two ].each do |viewer|
      sign_in_as viewer if viewer
      get deck_path(deck)

      assert_response :success
      assert_select "turbo-frame#deck_suggestions, turbo-frame#style_profile, a[href='/style_profile'], .deck-line-controls, .deck-suggestions", 0
      assert_select "li.deck-line .deck-line-count", text: "4x"
    end
  end

  test "LAY-76 the edit page shows the creation's panel with the current name and visibility and no name chips" do
    deck = Deck.create!(user: @one, name: "My Deck", public: true)
    sign_in_as @one

    get edit_deck_path(deck)

    assert_response :success
    assert_select ".deck-new-header a.deck-back[href=?]", deck_path(deck), text: "Voltar ao deck"
    assert_select ".deck-new-header h1", "Editar deck"
    assert_select ".deck-new-form form[action=?]", deck_path(deck) do
      assert_select "label", "Nome"
      assert_select "input[name='deck[name]'][value='My Deck'].form-control-lg"
      assert_select "legend", "Visibilidade"
      assert_select "input[type=radio][name='deck[public]'][value='true'][checked]"
      assert_select "input[type=radio][name='deck[public]'][value='false'][checked]", 0
      assert_select "p", "Visível apenas para você enquanto monta."
      assert_select "p", "Pode ser compartilhado por link direto."
      assert_select "button.name-suggestion", 0
      assert_select "button[type=submit]", "Salvar"
    end

    patch deck_path(deck), params: { deck: { name: "Renamed", public: "false" } }
    assert_redirected_to deck_path(deck.reload)
    assert_equal [ "Renamed", false ], [ deck.name, deck.public ]
  end

  test "LAY-77 Cancelar on the edit page goes back to the deck and the creation's still goes to the list" do
    deck = Deck.create!(user: @one, name: "My Deck")
    sign_in_as @one

    get edit_deck_path(deck)
    assert_select ".deck-new-form a.btn[href=?]", deck_path(deck), text: "Cancelar"

    get new_deck_path
    assert_select ".deck-new-form a.btn[href=?]", decks_path, text: "Cancelar"
  end

  test "LAY-78 an invalid edit is a 422 that keeps the typed name, the chosen visibility and the errors and saves nothing" do
    deck = Deck.create!(user: @one, name: "My Deck")
    sign_in_as @one

    patch deck_path(deck), params: { deck: { name: "", public: "true" } }

    assert_response :unprocessable_content
    assert_select ".deck-new-form ul.error li", /Nome/
    assert_select "input[name='deck[name]'][value='']"
    assert_select "input[type=radio][name='deck[public]'][value='true'][checked]"
    assert_equal [ "My Deck", false ], [ deck.reload.name, deck.public ]
  end

  test "LAY-89 the deck page links open the preview and its panel keeps it open" do
    sign_in_as @one

    get deck_path(public_deck)

    assert_select ".deck-page a[data-action='mouseenter->card-preview#show focus->card-preview#show mouseleave->card-preview#hide blur->card-preview#hide'][data-card-preview-template-param]", minimum: 1
    assert_select "#card-preview[data-card-preview-target=panel][data-action='mouseenter->card-preview#keep focusin->card-preview#keep mouseleave->card-preview#hide focusout->card-preview#hide']", 1
  end

  test "LAY-100 the preview button of a deck line is its own flex item after the link, in the crypt and the library" do
    sign_in_as @one

    get deck_path(public_deck)

    assert_select "section[aria-labelledby=deck-crypt] li.deck-line .deck-line-name > a + button.deck-card-preview-toggle", minimum: 1
    assert_select "section[aria-labelledby=deck-library] li.deck-line .deck-line-name > a + button.deck-card-preview-toggle", minimum: 1
  end

  test "LAY-85 a line of the deck page opens on the image, with the text hidden and the flip button" do
    sign_in_as @one

    get deck_path(public_deck)

    template = Nokogiri::HTML.fragment(css_select("template[id^=card-preview-template-]").find { _1.inner_html.include?("<img") }.inner_html)
    assert_equal 1, template.css("[data-card-preview-target=image] img[src^='/card-images/']").size
    assert_not_nil template.at_css("[data-card-preview-target=text][hidden]")
    button = template.at_css("button[data-action='card-preview#flip']")
    assert_equal [ "Mostrar texto da carta", "Mostrar texto da carta", "false" ], [ button["aria-label"], button["title"], button["aria-pressed"] ]
    assert_not_nil button.at_css("svg.icon-arrow-repeat")
  end
end
