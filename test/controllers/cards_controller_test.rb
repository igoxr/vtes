require "test_helper"

class CardsControllerTest < ActionDispatch::IntegrationTest
  CRYPT_NAMES = [ "Aabbt Kindred", "Aaradhya, The Callous Tyrant", "Céleste Ancien", "Mzee", "Nameless Wanderer", "Sister Vigil" ].freeze
  LIBRARY_NAMES = [ ".44 Magnum", "Abbot", "Independent Gambit", "Path Devotion", "Spirit Ward", "Unaligned Vote" ].freeze


  # CAT-27 in the order listed by the spec: [label, canonical key].
  EXPANSIONS = [
    [ "ANY", "ANY" ],
    [ "ANY BCP (incl. Promo)", "BCP" ],
    [ "Promo", "PROMO" ],
    [ "Print-on-Demand (DTC)", "POD" ],
    [ "Fifth Edition (SoNY & NBr) '26", "5TH26" ],
    [ "New Blood III (Companion) '26", "NB26" ],
    [ "Fifth Edition (Sabbat) '25", "5TH25-SAB" ],
    [ "New Blood III '25", "NB25" ],
    [ "Fifth Edition (Hecata) '25", "5TH25-HEC" ],
    [ "Fifth Edition (Lasombra) '24", "5TH24-LAS" ],
    [ "30th Anniversary '24", "30TH" ],
    [ "Fifth Edition (Companion) '24", "5TH24-CMP" ],
    [ "New Blood II '23", "NB23" ],
    [ "Echoes of Gehenna '23", "EOG" ],
    [ "Shadows of Berlin '23", "SOB" ],
    [ "Fall of London '22", "FOL" ],
    [ "New Blood '22", "NB22" ],
    [ "Fifth Edition (Anarchs) '21", "5TH21" ],
    [ "Unleashed (Kickstarter) '21", "UNL" ],
    [ "Fifth Edition '20", "5TH20" ],
    [ "First Blood '19", "FB" ],
    [ "25th Anniversary '19", "25TH" ],
    [ "Sabbat Preconstructed '19", "SP19" ],
    [ "Anthology I '19", "ANT19" ],
    [ "Heirs to the Blood Reprint '18", "HTB18" ],
    [ "Keepers of Tradition Reprint '18", "KOT18" ],
    [ "Lost Kindred '18", "LK" ],
    [ "Anthology '17", "ANT17" ],
    [ "Anarchs Unbound (PDF) '16", "AU" ],
    [ "The Unaligned (PDF) '14", "TU" ],
    [ "Danse Macabre (PDF) '13", "DM" ],
    [ "Heirs to the Blood '10", "HTB10" ],
    [ "Ebony Kingdom '09", "EK" ],
    [ "Keepers of Tradition '08", "KOT08" ],
    [ "Twilight Rebellion '08", "TR" ],
    [ "Blood Shadowed Court '08", "BSC" ],
    [ "Lords of the Night '07", "LOTN" ],
    [ "Sword of Caine '07", "SOC" ],
    [ "Third Edition '06", "3RD" ],
    [ "Nights of Reckoning '06", "NOR" ],
    [ "Legacies of Blood '05", "LOB" ],
    [ "Kindred Most Wanted '05", "KMW" ],
    [ "10th Anniversary '04", "10TH" ],
    [ "Gehenna '04", "GEH" ],
    [ "Black Hand '03", "BH" ],
    [ "Anarchs '03", "ANA" ],
    [ "Camarilla Edition '02", "CE" ],
    [ "Bloodlines '01", "BL" ],
    [ "Final Nights '01", "FN" ],
    [ "Sabbat War '00", "SW" ],
    [ "Sabbat '96", "SAB" ],
    [ "Ancient Hearts '96", "AH" ],
    [ "Dark Sovereigns '95", "DS" ],
    [ "V:TES '95", "VTES" ],
    [ "Jyhad '94", "JYH" ]
  ].freeze

  # CAT-28.
  SECTS = [
    [ "ANY", "any" ], [ "Not Required", "not_required" ], [ "Camarilla", "camarilla" ], [ "Sabbat", "sabbat" ],
    [ "Laibon", "laibon" ], [ "Independent", "independent" ], [ "Anarch", "anarch" ], [ "Imbued", "imbued" ]
  ].freeze

  setup { assert import_catalog_fixture.success? }

  def listed_names
    css_select("tbody td:first-child a").map { _1.text.strip }
  end

  test "the catalog is public and needs no session (CAT-15)" do
    get cards_path

    assert_response :success
  end

  test "the default tab is crypt and lists only crypt cards (CAT-08)" do
    get cards_path

    assert_equal CRYPT_NAMES.sort_by { I18n.transliterate(_1).downcase }, listed_names
  end

  test "kind=library lists only library cards (CAT-08)" do
    get cards_path(kind: "library")

    assert_equal LIBRARY_NAMES, listed_names
  end

  test "an unknown kind falls back to crypt" do
    get cards_path(kind: "deck")

    assert_equal CRYPT_NAMES.size, listed_names.size
    assert_includes listed_names, "Mzee"
  end

  test "title and tab texts come from pt-BR.yml (CAT-19)" do
    get cards_path

    assert_select "title", text: "Catálogo de cartas"
    assert_select "h1", text: "Catálogo de cartas"
    assert_select "body > nav a[aria-current=page]", text: "Cripta"
    assert_select "body > nav a[href=?]", cards_path(kind: "library"), text: "Biblioteca"
    assert_select ".translation_missing", count: 0
  end

  test "a NUL byte in the term does not break the public page" do
    get cards_path, params: { q: "mzee\0" }

    assert_response :success
    assert_equal [ "Mzee" ], listed_names
  end

  def assert_controls(*names)
    names.each { |name| assert_select "form [name=?]", name }
  end

  def options_of(name)
    # The chip is a native input followed by its label[for] (BSD-08), no longer nested.
    css_select("form input[name='#{name}']").map { |input| [ css_select("form label[for='#{input["id"]}']").first.text.strip, input["value"] ] }
  end

  def selected_values(name)
    css_select("form input[name='#{name}'][checked]").map { _1["value"] }
  end

  test "the crypt form offers clan, discipline, capacity, group, sect, title, traits and printing fields (CAT-10, CAT-25)" do
    get cards_path

    assert_select "form[action=?][method=get]", cards_path
    assert_controls "q", "scope", "regex", "clans[]", "disciplines[]", "capacities[]", "groups[]", "sects[]",
                    "titles[]", "traits[]", "expansions[]", "set_mode", "print_status", "precons[]", "artists[]"
    assert_select "form [name=?]", "types[]", count: 0
    assert_select "form [name=?]", "pool_costs[]", count: 0
  end

  test "the library form offers type, discipline, clan, sect, title, cost, traits and printing fields (CAT-10, CAT-25)" do
    get cards_path(kind: "library")

    assert_controls "q", "scope", "regex", "types[]", "disciplines[]", "clans[]", "sects[]", "titles[]",
                    "pool_costs[]", "blood_costs[]", "conviction_costs[]", "traits[]",
                    "expansions[]", "set_mode", "print_status", "precons[]", "artists[]"
    assert_select "form [name=?]", "capacities[]", count: 0
    assert_select "form [name=?]", "groups[]", count: 0
  end

  test "the expansion control lists the 55 CAT-27 labels in order with the canonical key as value, ANY selected (CAT-27)" do
    get cards_path

    assert_equal 55, EXPANSIONS.size
    assert_equal EXPANSIONS, options_of("expansions[]")
    assert_equal [ "ANY" ], selected_values("expansions[]")
  end

  test "the sect control lists the 8 CAT-28 options in order, ANY selected by default (CAT-28)" do
    get cards_path(kind: "library")

    assert_equal SECTS, options_of("sects[]")
    assert_equal [ "any" ], selected_values("sects[]")
  end

  test "a submitted expansion and sect are selected and ANY is not (CAT-27, CAT-28)" do
    get cards_path(expansions: [ "NB22" ], sects: [ "camarilla", "sabbat" ])

    assert_equal [ "NB22" ], selected_values("expansions[]")
    assert_equal [ "camarilla", "sabbat" ], selected_values("sects[]")
  end

  test "labels come from pt-BR.yml (CAT-19)" do
    get cards_path

    assert_select "legend", text: "Atributos"
    assert_select "legend", text: "Impressões"
    assert_select "button[type=submit]", text: "Buscar"
    assert_select "label", text: /Expressão regular/
    assert_select "a[href=?]", cards_path(kind: "crypt"), text: "Limpar critérios"
    assert_select ".translation_missing", count: 0
  end

  test "submitted filters appear checked and the crypt discipline offers any level and superior" do
    get cards_path(clans: [ "Toreador" ], disciplines: [ "ANI" ], capacities: [ "7" ], groups: [ "5" ], regex: "1", q: "cel")

    assert_select "input[type=checkbox][name=?][value=?][checked]", "clans[]", "Toreador"
    assert_select "input[type=checkbox][name=?][value=?]", "clans[]", "Ventrue"
    assert_select "input[type=checkbox][name=?][value=?]:not([checked])", "clans[]", "Ventrue"
    assert_select "input[type=checkbox][name=?][value=?][checked]", "disciplines[]", "ANI"
    assert_select "input[type=checkbox][name=?][value=?]:not([checked])", "disciplines[]", "ani"
    assert_select "input[type=checkbox][name=?][value=?][checked]", "capacities[]", "7"
    assert_select "input[type=checkbox][name=?][value=?][checked]", "groups[]", "5"
    assert_select "input[type=checkbox][name=regex][checked]"
    assert_select "input[name=q][value=?]", "cel"
  end

  # The submitted values of the discipline chip whose inputs carry this code, any case.
  def discipline_chip_values(code)
    chip = css_select("span.discipline-chip").find { |span| span.css("input").any? { _1["value"].casecmp?(code) } }
    chip&.css("input[type=checkbox][name='disciplines[]']")&.map { _1["value"] }
  end

  test "the crypt filter shows one cycling chip per discipline, not a basic and a superior chip (LRF-04)" do
    get cards_path(kind: "crypt")

    chips = css_select("fieldset.filter-group span.discipline-chip[data-controller=discipline-chip]")
    assert_equal 11, chips.size
    assert_equal 1, chips.count { |chip| chip.css("input").any? { _1["value"] == "ani" } }
    assert_equal [ "ani", "ANI" ], discipline_chip_values("ani").sort_by(&:swapcase)
    assert_select "fieldset.filter-group label", text: /\(superior\)/, count: 0
  end

  test "a chip label holds only the discipline name besides its glyph (LRF-05)" do
    get cards_path(kind: "crypt", disciplines: [ "ANI", "cel" ])

    { "ANI" => "disc/sup/ani", "cel" => "disc/inf/cel" }.each do |code, file|
      label = css_select("input[value=#{code}]:not([hidden]) + label.btn").first.dup
      assert_equal file, label.at_css("span:not([hidden]) > svg.icon-krcg[aria-hidden=true]")["data-krcg"]
      label.css(".visually-hidden").each(&:remove)
      assert_equal code.casecmp?("ani") ? "Animalism" : "Celerity", label.text.squish
    end
  end

  test "chip states are accessible text and keep the filter's codes and results (LRF-06)" do
    get cards_path(kind: "crypt", disciplines: [ "ANI" ])

    assert_equal [ "Aaradhya, The Callous Tyrant" ], listed_names
    assert_select "input[value=ANI][checked]:not([hidden]) + label .visually-hidden", text: "superior"

    get cards_path(kind: "crypt", disciplines: [ "ani" ])

    assert_equal [ "Aaradhya, The Callous Tyrant", "Céleste Ancien", "Mzee" ], listed_names
    assert_select "input[value=ani][checked]:not([hidden]) + label .visually-hidden", text: "básico"
    assert_select "input[value=pot]:not([checked]) + label .visually-hidden", text: "não selecionado"

    get cards_path(kind: "crypt", disciplines: [ "ani", "ANI" ])

    assert_equal [ "Aaradhya, The Callous Tyrant", "Céleste Ancien", "Mzee" ], listed_names
    assert_select "input[value=ani][checked] + label .visually-hidden", text: "básico"
  end

  test "a chip offers superior only where some card has it, and library chips only one level (LRF-07)" do
    get cards_path(kind: "crypt")

    assert_equal [ "def" ], discipline_chip_values("def")
    assert_equal [ "cel" ], discipline_chip_values("cel")
    assert_equal [ "aus", "AUS" ], discipline_chip_values("aus").sort_by(&:swapcase)

    get cards_path(kind: "library")

    assert_equal 4, css_select("span.discipline-chip").size
    assert_equal [ "ani" ], discipline_chip_values("ani")
    assert_equal [ "spi" ], discipline_chip_values("spi")
  end

  test "an invalid regex shows the pt-BR message, lists nothing and keeps term and filters (CAT-24)" do
    get cards_path(regex: "1", q: "(abc", clans: [ "Toreador" ], scope: "name")

    assert_response :success
    assert_select "[role=alert]", text: "O padrão da expressão regular é inválido. Corrija o termo; os demais filtros foram mantidos."
    assert_select "tbody tr", count: 0
    assert_select "input[name=q][value=?]", "(abc"
    assert_select "input[type=checkbox][name=regex][checked]"
    assert_select "input[type=checkbox][name=?][value=?][checked]", "clans[]", "Toreador"
    assert_select "select[name=scope] option[selected][value=name]"
  end

  test "a regex that times out shows the pt-BR message and keeps the filters (CAT-24)" do
    now = Time.current
    Card.insert_all!([ { id: 290001, kind: "crypt", name: "Slow Vampire", card_type: "Vampire", crypt_group: "3",
                         text: "#{"a" * 1501}z", created_at: now, updated_at: now } ])
    Card.where(id: 290001).update_all("name_search = unaccent(name), text_search = unaccent(text)")

    stub_const(Catalog::Search::RegexTerm, :TIMEOUT, "200ms") do
      get cards_path(regex: "1", q: '^(a+)(a+)\1\2z$', scope: "text", groups: [ "3" ])
    end

    assert_response :success
    assert_select "[role=alert]", text: "A busca por expressão regular demorou demais e foi interrompida. Simplifique o padrão."
    assert_select "tbody tr", count: 0
    assert_select "input[type=checkbox][name=?][value=?][checked]", "groups[]", "3"
  end

  test "NUL bytes in a regex term or in an array filter do not break the page" do
    get cards_path, params: { regex: "1", q: "mz\0ee" }

    assert_response :success
    assert_equal [ "Mzee" ], listed_names

    get cards_path, params: { clans: [ "Toreador\0" ] }

    assert_response :success
    assert_equal [ "Céleste Ancien" ], listed_names
  end

  test "malformed filter parameters are ignored without an error" do
    get "/cards?kind[]=x&q[a]=b&scope=%27&set_mode=drop&print_status=x&sects[a]=b&expansions[][x]=y&page[]=3"

    assert_response :success
    assert_select "form"
  end

  # Crypt cards the fixture lacks, with the search columns filled as the importer does.
  def insert_fillers(count)
    now = Time.current
    Card.insert_all!((1..count).map do |number|
      { id: 280000 + number, kind: "crypt", name: format("Filler %02d", number), card_type: "Vampire", crypt_group: "3",
        capacity: 5, text: "", created_at: now, updated_at: now }
    end)
    Card.where(id: 280001..(280000 + count)).update_all("name_search = unaccent(name), text_search = unaccent(text)")
  end

  def link_href(text)
    css_select("a").find { _1.text.strip == text }&.[]("href")
  end

  def query_of(href) = Rack::Utils.parse_nested_query(URI(href).query)

  test "the next link keeps kind, term, scope, regex and filters and page 2 shows the rest (CAT-13)" do
    insert_fillers(55)
    criteria = { "kind" => "crypt", "q" => "filler", "scope" => "name", "groups" => [ "3" ], "capacities" => [ "5" ] }

    get cards_path(criteria)

    assert_equal 50, listed_names.size
    assert_equal "Filler 01", listed_names.first
    assert_nil link_href("Anterior")
    assert_equal criteria.merge("page" => "2"), query_of(link_href("Próxima"))

    get link_href("Próxima")

    assert_equal (51..55).map { format("Filler %02d", _1) }, listed_names
    assert_nil link_href("Próxima")
    assert_equal criteria.merge("page" => "1"), query_of(link_href("Anterior"))
  end

  test "the pagination links keep the regex flag (CAT-13)" do
    insert_fillers(55)
    criteria = { "kind" => "crypt", "q" => "^filler", "scope" => "name", "regex" => "1", "groups" => [ "3" ] }

    get cards_path(criteria)

    assert_equal criteria.merge("page" => "2"), query_of(link_href("Próxima"))
    get link_href("Próxima")
    assert_equal 5, listed_names.size
  end

  test "the total and the page position are shown in pt-BR" do
    insert_fillers(55)

    get cards_path(q: "filler")

    assert_select "p", text: "55 cartas encontradas (Página 1 de 2)"
  end

  test "criteria without a match show the pt-BR empty state with a link to clear them (CAT-14)" do
    get cards_path(q: "zzzz-no-card")

    assert_select "p", text: /Nenhuma carta encontrada para os critérios informados/
    assert_select "tbody tr", count: 0
    assert_equal "/cards?kind=crypt", link_href("Limpar critérios")

    get cards_path(kind: "library", q: "zzzz-no-card")

    assert_equal "/cards?kind=library", css_select("p a").find { _1.text == "Limpar critérios" }["href"]
  end

  test "a page past the last one answers 200 with a link back to the last page and no empty state" do
    insert_fillers(55)

    get cards_path(q: "filler", page: 99)

    assert_response :success
    assert_select "tbody tr", count: 0
    assert_select "p", text: /Esta página está além do último resultado/
    assert_select "p", text: /Nenhuma carta encontrada/, count: 0
    assert_equal "2", query_of(link_href("Ir para a última página"))["page"]
    assert_nil link_href("Anterior")
  end

  test "an invalid page number falls back to the first page" do
    get cards_path(page: "abc")
    assert_equal 6, listed_names.size

    get cards_path(page: "-3")
    assert_equal 6, listed_names.size

    get cards_path(page: "99999999999999999999999")
    assert_response :success
    assert_select "tbody tr", count: 0
  end

  test "a result shows its name as a link, its type and short attributes" do
    get cards_path(q: "celeste")

    assert_select "td:first-child a[href=?]", card_path(Card.find(200002)), text: "Céleste Ancien"
    assert_equal [ "Céleste Ancien", "Vampire", "Toreador", "7", "5" ], css_select("tbody tr").find { _1.text.include?("Céleste") }.css("td").map { _1.text.strip }
  end

  # The text of the <dd> that follows the <dt> with this label on the card page, without the
  # decorative icon glyphs.
  def attribute(label)
    value = css_select("dt").find { _1.text.strip == label }.next_element.dup
    value.css(".icon").each(&:remove)
    value.text.strip
  end

  # The visible text of the Disciplinas section: chip names with the "&" and "/" of library groups.
  def disciplines_section
    section = css_select("h2#card-disciplines").first.next_element.dup
    section.css(".icon, .visually-hidden").each(&:remove)
    section.text.squish
  end

  test "crypt and library cards open in two columns with the ID beside the name (LRF-01)" do
    { 200002 => "Céleste Ancien", 100003 => "Spirit Ward" }.each do |id, name|
      get card_path(id)

      assert_select ".page-bar" do
        assert_select "nav[aria-label=Trilha] a[href=?]", cards_path(kind: Card.find(id).kind), text: Card.find(id).crypt? ? "Cripta" : "Biblioteca"
      end
      assert_select ".card-detail-badges > .badge.card-detail-id:last-child", text: "ID: ##{id}"
      assert_select ".related-decks a[href=?]", twda_decks_path(card_id: id), text: "Decks vencedores com esta carta"
      assert_select ".card-detail > .card-detail-aside + .card-detail-main", 1
      assert_select ".card-detail-aside > .card-art-placeholder + h2#card-artists"
      assert_select ".card-detail-aside .card-detail-box h2", text: "Decks"
      assert_select ".card-detail-main > .card-detail-heading > h1", text: name
      main = css_select(".card-detail-main").first
      sections = main.css(".card-detail-heading, .card-detail-text, dl.card-attributes, h2").map { _1["class"].presence || _1.text.strip }
      assert_equal [ "card-detail-heading", "card border-#{Card.find(id).kind} card-detail-text", "card-attributes", "Disciplinas", "Impressões (Printings)", "Decks Relacionados" ], sections
    end
  end

  # A TWDA deck with one resolved crypt line, for the detail pages of LRF-19 and LRF-22.
  def twda_deck_fixture
    event = Twda::Event.create!(identity_key: "lrf", name: "Evento LRF", date: "2022-05-01")
    Twda::Deck.create!(external_id: "lrf1", event:, name: "Deck LRF").tap do |deck|
      deck.deck_cards.create!(card_id: 200002, external_card_id: 200002, kind: "crypt", count: 2, position: 0, printed_name: "Céleste Ancien")
    end
  end

  test "card, precon and TWDA details share the detail frame: sidebar, navbar, centred page bar; listings do not (LRF-19)" do
    deck = twda_deck_fixture

    [ card_path(200002), card_path(100003), precon_path("httb-psal"), twda_deck_path(deck) ].each do |path|
      get path

      assert_response :success, path
      assert_select "body[data-page-frame=lean][data-controller=sidebar]", 1, path
      assert_select "body > nav.navbar .sidebar-trigger[aria-controls=sidebar]", 1, path
      assert_select "body > aside#sidebar", 1, path
      assert_select "body > .page-bar nav[aria-label=Trilha]", 1, path
      assert_select "body > footer", { text: /Dark Pack/ }, path
    end

    [ cards_path(kind: "crypt"), cards_path(kind: "library"), precons_path, twda_decks_path ].each do |path|
      get path
      assert_select "body[data-page-frame]", 0, path
      assert_select "body > aside#sidebar", 1, path
    end
  end

  test "the detail frame centres the page at 66rem in the compiled stylesheet (LRF-19)" do
    css = Rails.root.join("app/assets/builds/application.css").read.gsub(/\s+/, "")

    assert_match(/body\[data-page-frame=["']?lean["']?\]>main>\*\{max-inline-size:66rem;margin-inline:auto;?\}/, css)
  end

  test "Precons sits in the sidebar Decks group right before Vencedores and right before Decks Vencedores in the top bar (LRF-20)" do
    get root_path

    assert_equal [ "Biblioteca", "Cripta" ], css_select("#sidebar [aria-labelledby=sidebar-cards] a").map(&:text)
    assert_equal [ "Precons", "Vencedores" ], css_select("#sidebar [aria-labelledby=sidebar-decks] a").map(&:text)
    top = css_select("body > nav a.nav-link").map(&:text)
    assert_equal top.index("Decks Vencedores") - 1, top.index("Precons")
    assert_equal [ precons_path, twda_decks_path ], css_select("#sidebar [aria-labelledby=sidebar-decks] a").map { _1["href"] }

    sign_in_as users(:one)
    get root_path

    assert_equal [ "Precons", "Vencedores" ], css_select("#sidebar [aria-labelledby=sidebar-decks] a").map(&:text)
    assert_equal [ "Minha coleção", "Meus decks", "Assistente" ], css_select("#sidebar [aria-labelledby=sidebar-inventory] a").map(&:text)
  end

  test "sidebar group titles are bolder and larger than 600 and --text-xs, from the design tokens (LRF-21)" do
    css = Rails.root.join("app/assets/builds/application.css").read.gsub(/\s+/, "")
    rule = css[/\.sidebar-heading\{[^}]*\}/]
    tokens = Rails.root.join("app/assets/stylesheets/tokens.css").read

    weight = rule[/font-weight:(\d+)/, 1].to_i
    size = rule[/font-size:var\(--([a-z-]+)\)/, 1]
    rem = tokens[/--#{size}: ([\d.]+)rem/, 1].to_f
    assert_operator weight, :>, 600
    assert_operator rem, :>, tokens[/--text-xs: ([\d.]+)rem/, 1].to_f
    assert_operator rem, :<=, tokens[/--text-base: ([\d.]+)rem/, 1].to_f

    get root_path
    assert_select "#sidebar p.sidebar-heading", 2
  end

  # The breadcrumb of the page: [text, href, aria-current] of each item, from the home.
  def trail
    css_select("body > .page-bar > nav.breadcrumb-trail[aria-label=Trilha] > ol.breadcrumb > li.breadcrumb-item")
      .map { |item| [ item.text.squish, item.at_css("a")&.[]("href"), item["aria-current"] ] }
  end

  HOME = [ "Início", "/", nil ].freeze

  test "every page of the breadcrumb map shows its trail: house home link, linked ancestors, current page (LRF-22)" do
    deck = twda_deck_fixture
    user = users(:one)

    get root_path
    # The home of `/` shows " / Início" after the house (TAI-27): the slash is aria-hidden and
    # Início became visible text, so the visually-hidden span of the home is checked on the
    # other routes' home link below instead.
    assert_equal [ [ "/ Início", nil, "page" ] ], trail
    assert_select "body > .page-bar li.breadcrumb-item.active svg.icon-house[aria-hidden=true]", 1
    assert_select "body > .page-bar li.breadcrumb-item.active > span:not([aria-hidden]):not(.visually-hidden)", "Início"

    anonymous = {
      cards_path(kind: "crypt") => [ [ "Cripta", nil, "page" ] ],
      cards_path(kind: "library") => [ [ "Biblioteca", nil, "page" ] ],
      card_path(200002) => [ [ "Cripta", cards_path(kind: "crypt"), nil ], [ "Céleste Ancien", nil, "page" ] ],
      card_path(100003) => [ [ "Biblioteca", cards_path(kind: "library"), nil ], [ "Spirit Ward", nil, "page" ] ],
      precons_path => [ [ "Precons", nil, "page" ] ],
      precon_path("httb-psal") => [ [ "Precons", precons_path, nil ], [ "Heirs to the Blood · PSal", nil, "page" ] ],
      twda_decks_path => [ [ "Decks Vencedores", nil, "page" ] ],
      twda_deck_path(deck) => [ [ "Decks Vencedores", twda_decks_path, nil ], [ "Deck LRF", nil, "page" ] ],
      new_session_path => [ [ "Acesso", nil, nil ], [ "Entrar", nil, "page" ] ],
      new_registration_path => [ [ "Acesso", nil, nil ], [ "Criar conta", nil, "page" ] ],
      new_confirmation_path => [ [ "Acesso", nil, nil ], [ "Confirmar conta", nil, "page" ] ],
      new_password_path => [ [ "Acesso", nil, nil ], [ "Redefinir senha", nil, "page" ] ],
      edit_password_path(user.password_reset_token) => [ [ "Acesso", nil, nil ], [ "Redefinir senha", nil, "page" ] ]
    }
    anonymous.each do |path, expected|
      get path
      assert_response :success, path
      assert_equal [ HOME, *expected ], trail, path
      assert_select "body > .page-bar li.breadcrumb-item a[href='/'] svg.icon-house[aria-hidden=true]", 1, path
      assert_select "body > .page-bar li.breadcrumb-item a[href='/'] .visually-hidden", "Início"
    end

    own = Deck.create!(user:, name: "Meu Deck")
    item = CollectionItem.create!(user:, printing: Card.find(200002).printings.first, quantity: 1)
    sign_in_as user
    signed_in = {
      new_twda_deck_copy_path(deck) => [ [ "Decks Vencedores", twda_decks_path, nil ], [ "Deck LRF", twda_deck_path(deck), nil ], [ "Copiar deck", nil, "page" ] ],
      decks_path => [ [ "Meus decks", nil, "page" ] ],
      new_deck_path => [ [ "Meus decks", decks_path, nil ], [ "Novo deck", nil, "page" ] ],
      deck_path(own) => [ [ "Meus decks", decks_path, nil ], [ "Meu Deck", nil, "page" ] ],
      edit_deck_path(own) => [ [ "Meus decks", decks_path, nil ], [ "Meu Deck", deck_path(own), nil ], [ "Editar", nil, "page" ] ],
      deck_comparison_path(own) => [ [ "Meus decks", decks_path, nil ], [ "Meu Deck", deck_path(own), nil ], [ "Comparação", nil, "page" ] ],
      deck_suggestions_path(own) => [ [ "Meus decks", decks_path, nil ], [ "Meu Deck", deck_path(own), nil ], [ "Sugestões", nil, "page" ] ],
      new_deck_import_path(own) => [ [ "Meus decks", decks_path, nil ], [ "Meu Deck", deck_path(own), nil ], [ "Importar", nil, "page" ] ],
      collection_path => [ [ "Minha coleção", nil, "page" ] ],
      edit_collection_item_path(item) => [ [ "Minha coleção", collection_path, nil ], [ "Editar item", nil, "page" ] ],
      new_collection_import_path => [ [ "Coleção", collection_path, nil ], [ "Importar coleção", nil, "page" ] ],
      account_path => [ [ "Conta", nil, "page" ] ],
      style_profile_path => [ [ "Perfil", nil, nil ], [ "Meu estilo", nil, "page" ] ]
    }
    signed_in.each do |path, expected|
      get path
      assert_response :success, path
      assert_equal [ HOME, *expected ], trail, path
    end

    post deck_import_path(own), params: { text: "Crypt\n1x Céleste Ancien\n" }
    assert_equal [ HOME, [ "Meus decks", decks_path, nil ], [ "Meu Deck", deck_path(own), nil ], [ "Importar", nil, "page" ] ], trail

    post collection_import_path, params: { file: fixture_file_upload("collection_import/mixed.csv", "text/csv") }
    get collection_import_path
    assert_response :success
    assert_equal [ HOME, [ "Coleção", collection_path, nil ], [ "Importar coleção", nil, "page" ] ], trail
  end

  test "the home breadcrumb shows the house icon followed by / Início, only on / (TAI-27)" do
    get root_path
    home = css_select("body > .page-bar li.breadcrumb-item.active[aria-current=page]").sole
    assert_equal %w[svg span span], home.element_children.map(&:name)
    assert_equal [ "icon-house", " / ", "true", "Início" ],
                 [ home.at_css("> svg")["class"], home.css("> span")[0].text, home.css("> span")[0]["aria-hidden"], home.css("> span")[1].text ]
    assert_equal "/ Início", home.text.squish
    assert_includes home.css("> span")[0].classes, "breadcrumb-home-divider"
    css = Rails.root.join("app/assets/builds/application.css").read.gsub(/\s+/, "")
    assert_includes css, ".page-bar.breadcrumb-home-divider{padding-inline:var(--bs-breadcrumb-item-padding-x)}",
                    "the slash keeps the spacing of the other dividers inside the flex item"

    [ cards_path(kind: "crypt"), precons_path ].each do |path|
      get path
      assert_equal HOME, trail.first, path
      assert_no_match(%r{/ Início}, css_select("body > .page-bar").sole.text.squish, path)
    end
  end

  test "the collection and item edit breadcrumbs say Minha coleção (TAI-32)" do
    user = users(:one)
    item = CollectionItem.create!(user:, printing: Card.find(200002).printings.first, quantity: 1)
    sign_in_as user

    get collection_path
    assert_equal [ HOME, [ "Minha coleção", nil, "page" ] ], trail
    get edit_collection_item_path(item)
    assert_equal [ HOME, [ "Minha coleção", collection_path, nil ], [ "Editar item", nil, "page" ] ], trail
    # The collection import keeps "Coleção" (TAI-32 names only these two pages).
    get new_collection_import_path
    assert_equal [ HOME, [ "Coleção", collection_path, nil ], [ "Importar coleção", nil, "page" ] ], trail
  end

  test "the breadcrumb is a full-width sticky bar right below the top bar, its items centred with the house (LRF-24)" do
    [ root_path, cards_path(kind: "crypt"), card_path(200002), precon_path("httb-psal") ].each do |path|
      get path

      assert_select "body > nav.navbar + div.page-bar > nav.breadcrumb-trail[aria-label=Trilha]", 1, path
      assert_select "main .breadcrumb-trail", 0, path
    end

    css = Rails.root.join("app/assets/builds/application.css").read
    assert_match(/body>\.page-bar\{position:sticky;top:var\(--bar-height\);z-index:2;[^}]*min-block-size:var\(--crumbs-height\)/, css)
    assert_includes css, "body>.page-bar{grid-area:crumbs}"
    assert_includes css, ".page-bar .breadcrumb-item{display:flex;align-items:center}"
    assert_includes css, ".page-bar .breadcrumb{"
  end

  test "from 48rem the breadcrumb covers only the content column and the sidebar runs full height below the navbar (LRF-26)" do
    css = Rails.root.join("app/assets/builds/application.css").read

    assert_includes css, 'grid-template-areas:"bar bar" "aside crumbs" "aside main" "footer footer"'
    assert_includes css, "body>aside{position:sticky;top:var(--bar-height);align-self:start;block-size:calc(100vh - var(--bar-height) - var(--footer-height))"
    assert_not_includes css, "body:has(>.page-bar)>aside"
    assert_includes css, 'html[data-sidebar=collapsed] body{grid-template-columns:minmax(0, 1fr);grid-template-areas:"bar" "crumbs" "main" "footer"}'
    assert_includes css, 'grid-template-areas:"bar" "crumbs" "aside" "main" "footer"'

    get card_path(200002)
    assert_select "body > nav.navbar + div.page-bar + aside#sidebar", 1
  end

  test "the expanded sidebar is final from the first paint: no sheet header, no overflow, without waiting for JS (LRF-27)" do
    css = Rails.root.join("app/assets/builds/application.css").read
    wide = css[/@media\(width >= 48rem\)\{html\[data-sidebar=collapsed\] \.sidebar\{display:none\}[^@]*\}\}/]

    assert wide, "the wide sidebar rules"
    assert_includes wide, ".sidebar .offcanvas-header{display:none}"
    assert_includes wide, ".sidebar .offcanvas-body{display:flex;flex-grow:0;padding:0;overflow-y:visible}"
    assert_includes wide, ".sidebar .offcanvas-body>nav{min-block-size:calc(100vh - var(--bar-height) - var(--footer-height))}"
    assert_includes css, "body>aside{position:sticky;top:var(--bar-height);align-self:start;block-size:calc(100vh - var(--bar-height) - var(--footer-height));overflow-y:auto}"

    get card_path(200002)
    assert_select "aside#sidebar.offcanvas-start.sidebar:not(.offcanvas-md)", 1
    assert_select "aside#sidebar .offcanvas-header .sidebar-close", 1
    assert_includes css, "@media(width < 48rem){html[data-js] .sidebar:not(.offcanvas-md){display:none}"
  end

  test "the not found pages carry no trail (LRF-22)" do
    [ "/cards/999999", precon_path("nope"), twda_deck_path("nope") ].each do |path|
      get path
      assert_response :not_found, path
      assert_select "nav.breadcrumb-trail", 0, path
    end
  end

  test "the breadcrumb replaces the way back on the details; the card bar holds only the trail (LRF-23)" do
    deck = twda_deck_fixture

    get card_path(200002)
    assert_select "a", text: /Voltar/, count: 0
    assert_select ".page-bar" do
      assert_select "nav[aria-label=Trilha]", 1
      assert_select ".card-detail-id", 0
      assert_select "a.btn", 0
    end

    get precon_path("httb-psal")
    assert_select "a", text: /Voltar/, count: 0
    assert_select ".page-bar nav[aria-label=Trilha] a[href=?]", precons_path

    get twda_deck_path(deck)
    assert_select "a", text: /Voltar/, count: 0
    assert_select ".page-bar nav[aria-label=Trilha] a[href=?]", twda_decks_path
  end

  test "a library card shows its type and clan glyphs in the attribute cards (LRF-02)" do
    get card_path(100003)

    icons = ->(label) { css_select(".card-attribute").find { _1.at_css("dt").text == label }.css("span.icon[aria-hidden=true], svg.icon[aria-hidden=true]") }
    assert_equal [ "icon/combat" ], icons.("Tipo").map { _1["data-krcg"] }
    assert_equal %w[i u], icons.("Clã").map(&:text).sort
    assert_empty icons.("Requisito")
    assert_select ".card-detail-text dd strong", 0
  end

  test "a crypt card shows capacity and group as attribute cards, disciplines with icons and the artist year (LRF-02)" do
    get card_path(200002)

    assert_equal "7", css_select(".card-attribute").find { _1.at_css("dt").text == "Capacidade" }.at_css("dd").text.strip
    assert_equal "5", css_select(".card-attribute").find { _1.at_css("dt").text == "Grupo" }.at_css("dd").text.strip
    assert_equal [ "Vampire", "Grupo 5", "Capacidade 7", "Prince", "ID: #200002" ], css_select(".card-detail-badges > .badge").map { _1.text.strip }
    assert_select ".card-detail-badges > .badge > .badge.text-bg-primary.card-capacity-pill", text: "7"
    assert_equal [ "Advanced, Camarilla prince:", "+1 bleed" ], css_select(".card-detail-text dd strong").map(&:text)
    assert_equal [ "t" ], css_select(".card-attribute").find { _1.at_css("dt").text == "Clã" }.css("span.icon--clan[aria-hidden=true]").map(&:text)
    assert_equal "Prince", attribute("Título")
    assert_equal %w[disc/inf/ani disc/sup/aus disc/inf/cel disc/sup/pre], css_select(".card-disciplines .discipline-chip svg.icon-krcg[aria-hidden=true]").map { _1["data-krcg"] }
    assert_select ".card-attribute", 10

    get card_path(200001)

    assert_equal [ "Lawrence Snelly 2008" ], css_select("ul.card-artists li").map { _1.text.squish }
  end

  test "absent data is omitted, not invented: no rulings, image placeholder, no ambiguous year (LRF-03)" do
    get card_path(200002)

    assert_no_match(/Rulings|Arbitragens/, response.body)
    assert_select ".card-detail img", 0
    assert_select ".card-art-placeholder[role=img][aria-label=?]", "Imagem de Céleste Ancien indisponível", text: "Céleste Ancien"
    assert_equal [ "Ken Meyer, Jr.", "Other Artist" ], css_select("ul.card-artists li").map { _1.text.squish }

    get card_path(200003)

    assert_equal [ "Noora Hirvonen" ], css_select("ul.card-artists li").map { _1.text.squish }

    get card_path(100001)

    assert_equal [ "Equipment", "ID: #100001" ], css_select(".card-detail-badges .badge").map { _1.text.strip }
    assert_equal "Não informado", disciplines_section
  end

  test "a crypt card page shows its attributes (CAT-16)" do
    get card_path(200002)

    assert_response :success
    assert_select "h1", text: "Céleste Ancien"
    assert_equal "Vampire", attribute("Tipo")
    assert_equal "Celeste", attribute("Também conhecida como")
    assert_equal "7", attribute("Capacidade")
    assert_equal "5", attribute("Grupo")
    assert_equal "Toreador", attribute("Clã")
    assert_equal "Animalism Auspex Celerity Presence", disciplines_section
    assert_equal %w[básico superior básico superior], css_select(".card-disciplines .discipline-chip .visually-hidden").map(&:text)
    assert_equal "Camarilla", attribute("Seita")
    assert_equal "Prince", attribute("Título")
    assert_equal "advanced", attribute("Características")
    assert_equal "Advanced, Camarilla prince: +1 bleed.", attribute("Texto")

    get card_path(200003)
    assert_equal "Power and the Inner Voice", attribute("Caminho")
  end

  test "a library card page shows its attributes (CAT-16)" do
    get card_path(100003)

    assert_equal "Combat", attribute("Tipo")
    assert_equal "X", attribute("Custo em sangue")
    assert_equal "Spiritus / Animalism", disciplines_section
    assert_equal "Tremere, Tremere antitribu", attribute("Clã")
    assert_equal "justicar,inner circle", attribute("Requisito")
    assert_equal "An old ward.", attribute("Texto de ambientação")
    assert_equal "Prevent 1 damage.", attribute("Texto")

    get card_path(100002)
    assert_equal "Potence & Presence", disciplines_section

    get card_path(100004)
    assert_equal "Caine", attribute("Caminho")
    assert_equal "imbued", attribute("Requisito")
    assert_equal "+1", attribute("Capacidade (biblioteca)")
    assert_equal "Imbued", attribute("Seita")
    assert_equal "1", attribute("Custo em convicção")
  end

  test "the card resolves by its id, with or without the slug, and needs no session (CAT-15, CAT-16)" do
    get "/cards/200002-celeste-ancien"
    assert_response :success
    assert_select "h1", text: "Céleste Ancien"

    get "/cards/200002"
    assert_response :success
    assert_select "h1", text: "Céleste Ancien"
  end

  test "an absent attribute shows Não informado and no invented value (CAT-20)" do
    get card_path(200006)

    assert_equal "Não informado", disciplines_section
    assert_equal "Não informado", attribute("Seita")
    assert_equal "Não informado", attribute("Título")
    assert_equal "Não informado", attribute("Também conhecida como")
    assert_equal "2020", attribute("Banida")

    get card_path(100001)

    assert_equal "Não informado", attribute("Clã")
    assert_equal "Não informado", disciplines_section
    assert_equal "Não informado", attribute("Requisito")
    assert_equal "Não informado", attribute("Texto de ambientação")
    assert_equal "Não informado", attribute("Banida")
    assert_equal "2", attribute("Custo em pool")
  end

  test "the official text keeps its line breaks and is escaped" do
    get card_path(100001)

    assert_select "dt", text: "Texto"
    assert_select "dd br", count: 1
    assert_equal "Weapon: gun.Strike: 2R damage, with 1 optional maneuver each combat.", attribute("Texto")

    Card.where(id: 100001).update_all(text: "<i>raw</i>\nsecond")
    get card_path(100001)

    assert_select "dd i", count: 0
    assert_equal "<i>raw</i>second", attribute("Texto")
  end

  test "the card page texts come from pt-BR.yml (CAT-19)" do
    get card_path(200002)

    assert_select "nav[aria-label=Trilha] a[href=?]", cards_path(kind: "crypt"), text: "Cripta"
    assert_select ".translation_missing", count: 0
  end

  # Set, date and segments; the fourth cell is the collection column (COL-01).
  def printing_rows
    css_select(".card-detail-main > table tbody tr").map { |row| row.css("td").first(3).map { _1.text.strip } }
  end

  test "a card printed in two sets lists both with date and quantity (CAT-17)" do
    get card_path(200002)

    assert_select "h2", text: "Impressões (Printings)"
    assert_equal [ [ "Fifth Edition", "30/11/2020", "PL ×1" ],
                   [ "2008 Tournament promo", "03/02/2008", "Não informado" ] ], printing_rows
  end

  test "a bundle/precon segment of a printing links to that product's page (LRF-10)" do
    get card_path(100004)

    assert_includes printing_rows, [ "Fifth Edition", "30/11/2020", "SoNY ×1, NBr ×1, PH ×1" ]
    links = css_select(".card-detail-main > table tbody tr td:nth-child(3) a").map { [ _1.text, _1["href"] ] }
    assert_equal [ [ "SoNY ×1", "/precons/v5-sony" ], [ "NBr ×1", "/precons/v5-nbr" ], [ "PH ×1", "/precons/v5-ph" ] ], links

    follow = css_select("a[href='/precons/v5-ph']").first["href"]
    get follow
    assert_response :success
    assert_select "h1", "Fifth Edition · PH"
    assert_select "a[href='#{card_path(Card.find(100004))}']", "Path Devotion"
  end

  test "related decks list the precons holding the card, and a guest is invited to sign in (LRF-12)" do
    get card_path(100004)

    assert_select ".card-detail-main > .related-decks > h2#related-decks", "Decks Relacionados"
    assert_equal [ [ "Fifth Edition · NBr", "/precons/v5-nbr" ], [ "Fifth Edition · PH", "/precons/v5-ph" ], [ "Fifth Edition · SoNY", "/precons/v5-sony" ] ],
                 css_select(".related-precons tbody td a").map { [ _1.text, _1["href"] ] }
    assert_select ".related-user-decks-empty", text: "Nenhum deck adicionado ainda. Entre para adicionar a um deck"
    assert_select ".related-user-decks-empty a[href=?]", new_session_path, text: "Entre para adicionar a um deck"
    assert_select ".related-user-decks", 0

    get card_path(100006)

    assert_select ".related-precons", 0
    assert_select ".related-precons-empty", text: "Nenhum bundle ou precon contém esta carta."
  end

  test "the card bar drops the ID and winning decks link; the ID is the last badge and the link sits above Meus decks (LRF-25)" do
    [ 200002, 100003 ].each do |id|
      get card_path(id)

      assert_select "body > .page-bar .card-detail-id", 0
      assert_select "body > .page-bar a[href=?]", twda_decks_path(card_id: id), 0
      assert_equal "ID: ##{id}", css_select(".card-detail-badges > .badge").last.text.strip
      assert_select ".card-detail-badges > .badge.border.card-detail-id", 1
      section = css_select(".related-decks").first
      headings = section.css("h3, p.related-twda").map { _1.name == "h3" ? _1.text.strip : "link" }
      assert_equal [ "Bundles e precons", "link", "Meus decks" ], headings
      assert_equal twda_decks_path(card_id: id), section.at_css("p.related-twda a")["href"]
      assert_equal "Decks vencedores com esta carta", section.at_css("p.related-twda a").text
      assert_select ".related-user-decks-empty", text: "Nenhum deck adicionado ainda. Entre para adicionar a um deck"
    end
    assert_no_match(/Seus decks/, response.body)

    sign_in_as users(:one)
    get card_path(100006)

    assert_select ".related-decks h3", text: "Meus decks"
    assert_select ".related-user-decks-empty", text: "Nenhum dos meus decks contém esta carta."
  end

  test "the name keeps the Headline size and the badges, ID last, form one group beside it at the rem floor that wraps whole (LRF-25)" do
    css = Rails.root.join("app/assets/builds/application.css").read

    assert_includes css, ".card-detail-heading{display:flex;flex-wrap:wrap;align-items:center;gap:var(--space-1);"
    assert_match(/\.card-detail-heading h1[^{]*\{margin:0\}/, css)
    assert_no_match(/\.card-detail-heading h1[^{]*\{[^}]*font-size/, css)
    assert_includes css, ".card-detail-badges{display:flex;flex-wrap:wrap;align-items:center;gap:var(--space-1)}"
    assert_includes css, ".card-detail-heading .badge{font-size:var(--text-xs);font-weight:500;border-radius:var(--radius-pill);padding-inline:calc(var(--space-1)*1.5)}"
    assert_includes css, ".card-detail{display:grid;gap:var(--space-6)}"

    get card_path(200003)
    heading = css_select(".card-detail-heading").first
    assert_equal [ "h1", "span" ], heading.element_children.map(&:name)
    group = heading.at_css("> span.card-detail-badges")
    assert_equal 5, group.element_children.size
    assert_equal "ID: #200003", group.element_children.last.text.strip
    assert_includes group.element_children.last["class"], "card-detail-id"
  end

  test "on a detail the legal footer follows the content and the sidebar keeps the window height (LRF-19)" do
    css = Rails.root.join("app/assets/builds/application.css").read

    assert_includes css, "body[data-page-frame=lean]{min-block-size:calc(100vh + var(--footer-height))}"
    assert_includes css, "body[data-page-frame=lean]>footer{position:relative}"
    assert_includes css, "body[data-page-frame=lean]>aside{block-size:calc(100vh - var(--bar-height))}"
    assert_includes css, "body[data-page-frame=lean] .sidebar .offcanvas-body>nav{min-block-size:calc(100vh - var(--bar-height))}"

    get card_path(200002)
    assert_select "body[data-page-frame=lean] > footer", text: /Dark Pack/
    get cards_path(kind: "crypt")
    assert_select "body[data-page-frame]", 0
  end

  test "attribute and deck badge labels use the global uppercase micro-label of dt and legend (LRF-28)" do
    css = Rails.root.join("app/assets/builds/application.css").read

    assert_includes css, "dt,legend,.deck-detail-badge-label{font-size:var(--text-xs);font-weight:500;text-transform:uppercase;letter-spacing:.06em;color:var(--text-muted)}"
    assert_no_match(/[},]\.card-attribute dt[,{]/, css)
    assert_no_match(/\}\.deck-detail-badge-label\{/, css)
    assert_no_match(/text-transform:none/, css[/\.card-attribute[^{]*\{[^}]*\}/].to_s)

    deck = twda_deck_fixture
    get card_path(200002)
    assert_select ".card-attribute > dt", 10
    get precon_path("httb-psal")
    assert_select ".card-detail-badges > .badge > span.deck-detail-badge-label", 4
    assert_select ".deck-detail-summary .card-attribute > dt", text: "Total"
    get twda_deck_path(deck)
    assert_equal [ "TWDA · #{deck.event.name}", "Sem estratégia definida" ], css_select(".deck-detail-kicker .badge").map { _1.text.squish }
    assert_select ".deck-detail-summary .card-attribute > dt", minimum: 1
  end

  test "related precons use the printings table pattern and keep their precon links (LRF-29)" do
    get card_path(100004)

    printings, precons = css_select(".card-detail-main table")
    assert_equal printings["class"].split, precons["class"].split - [ "related-precons" ]
    assert_equal "related-precons", (precons["class"].split - printings["class"].split).join
    assert_equal [ "thead", "tbody" ], precons.element_children.map(&:name)
    assert_equal [ "Bundle ou precon", "Quantidade" ], precons.css("thead tr th").map { _1.text.strip }
    assert_equal [ [ "Fifth Edition · NBr", "/precons/v5-nbr", "×1" ], [ "Fifth Edition · PH", "/precons/v5-ph", "×1" ], [ "Fifth Edition · SoNY", "/precons/v5-sony", "×1" ] ],
                 precons.css("tbody tr").map { |row| link = row.at_css("td:first-child a"); [ link.text, link["href"], row.at_css("td:nth-child(2)").text.strip ] }
    assert_select ".related-decks ul.related-precons", 0
  end

  test "attribute cards take the text card's frame and tone, keeping the uppercase label (LRF-30)" do
    css = Rails.root.join("app/assets/builds/application.css").read
    assert_match(/\.card-attribute:not\(\.card\)\{[^}]*background:var\(--bg-surface\);border:1px solid var\(--bs-border-color\);border-radius:var\(--radius-md\)/, css)
    assert_no_match(/[},]\.card-attribute[,{][^}]*(background|border)/, css)
    assert_includes css, "dt,legend,.deck-detail-badge-label{font-size:var(--text-xs);font-weight:500;text-transform:uppercase;"
    assert_no_match(/\.card[^{,]*\s+dt\{[^}]*text-transform/, css)

    { 200002 => "crypt", 100004 => "library" }.each do |id, kind|
      get card_path(id)
      text_card = css_select(".card-detail-text").first["class"].split - [ "card-detail-text" ]
      assert_equal [ "card", "border-#{kind}" ], text_card
      attributes = css_select("dl.card-attributes > .card-attribute")
      assert_operator attributes.size, :>, 0
      attributes.each do |attribute|
        assert_equal text_card + [ "card-attribute" ], attribute["class"].split
        assert_equal [ "dt", "dd" ], attribute.element_children.map(&:name)
      end
    end

    get precon_path("httb-psal")
    assert_select ".deck-detail-summary > .card-attribute:not(.card)", minimum: 1
    assert_select ".deck-detail-summary > .card-attribute.card", 0
  end

  test "related decks list only the signed-in person's decks that hold the card (LRF-12)" do
    card = Card.find(100004)
    mine = Deck.create!(user: users(:one), name: "Meu Deck")
    mine.deck_cards.create!(card:, quantity: 2)
    Deck.create!(user: users(:one), name: "Sem a carta")
    Deck.create!(user: users(:two), name: "Deck Alheio").deck_cards.create!(card:, quantity: 1)
    sign_in_as users(:one)

    get card_path(card)

    assert_equal [ [ "Meu Deck", deck_path(mine) ] ], css_select(".related-user-decks li a").map { [ _1.text, _1["href"] ] }
    assert_match %r{\A/decks/#{mine.id}-meu-deck\z}, deck_path(mine)
    assert_select ".related-decks", text: /Entre para adicionar/, count: 0

    get card_path(200006)

    assert_select ".related-user-decks-empty", text: "Nenhum dos meus decks contém esta carta."
  end

  test "the side box keeps the existing add-to-deck form and collection stays per printing (LRF-13)" do
    Deck.create!(user: users(:one), name: "Deck B")
    Deck.create!(user: users(:one), name: "Deck A")
    sign_in_as users(:one)

    get card_path(200002)

    assert_select ".card-detail-aside .card-detail-box form[action=?][method=post]", deck_cards_path, 1
    assert_equal [ "Deck A", "Deck B" ], css_select(".card-detail-aside .card-detail-box select[name='deck_card[deck_id]'] option").map { _1.text }
    assert_select ".card-detail-aside .card-detail-box form", 1
    assert_select ".card-detail-aside form[action=?]", collection_items_path, 0
    assert_select ".card-detail-main table tbody tr form[action=?]", collection_items_path, 2
    assert_select ".related-decks form", 0
  end

  test "rarity, print-on-demand and unpublished segments stay plain text (LRF-11)" do
    get card_path(200001)

    assert_equal [ [ "/precons/kot-b" ] ], css_select(".card-detail-main > table tbody tr td:nth-child(3)").map { |cell| cell.css("a").map { _1["href"] } }.reject(&:empty?)
    assert_equal [ "C, B ×2", "DTC" ], printing_rows.map(&:last)

    Precon.find_by!(slug: "kot-b").destroy!
    get card_path(200001)
    assert_select ".card-detail-main > table tbody tr td:nth-child(3) a", 0
    assert_equal [ "C, B ×2", "DTC" ], printing_rows.map(&:last)

    get card_path(100006)
    assert_select ".card-detail-main > table tbody tr td:nth-child(3) a", 0
  end

  test "with a session each printing has an add-to-collection form (COL-01)" do
    sign_in_as users(:one)

    get card_path(200002)

    assert_select "th", text: "Coleção"
    assert_select ".card-detail-main > table tbody tr", 2
    assert_select ".card-detail-main > table tbody tr form[action=?][method=post]", collection_items_path, 2
    assert_select ".card-detail-main > table tbody tr form input[name='collection_item[quantity]'][value='1']", 2
    assert_select ".card-detail-main > table tbody tr form select[name='collection_item[condition]'] option", 12
    assert_select ".card-detail-main > table tbody tr form select[name='collection_item[language]'] option", 14
    assert_select ".card-detail-main > table tbody tr form button[type=submit]", text: "Adicionar", count: 2
    assert_select "a", text: "Adicionar à coleção (Fazer login)", count: 0
  end

  test "without a session each printing shows the sign-in link and no form (COL-05)" do
    get card_path(200002)

    assert_select ".card-detail-main > table tbody tr form", 0
    assert_select ".card-detail-main > table tbody tr a[href=?]", new_session_path, text: "Adicionar à coleção (Fazer login)", count: 2
  end

  test "KoT:C/B2 lists both segments of the printing, not collapsed (CAT-21)" do
    get card_path(200001)

    assert_equal [ "Keepers of Tradition", "19/11/2008", "C, B ×2" ], printing_rows.first
    assert_equal 2, printing_rows.size
  end

  test "a derived set without a date shows Não informado" do
    get card_path(200001)

    assert_equal [ "POD", "Não informado", "DTC" ], printing_rows.last
  end

  test "the card-level artists are listed in source order (CAT-17)" do
    get card_path(200002)

    assert_equal [ "Ken Meyer, Jr.", "Other Artist" ], css_select("h2 + ul li").map { _1.text.strip }
  end

  test "a card without printings or artists shows pt-BR messages" do
    card = Card.create!(id: 270001, kind: "crypt", name: "Never Printed", card_type: "Vampire")

    get card_path(card)

    assert_select "table", count: 0
    assert_select "p", text: "Esta carta não possui impressões importadas."
    assert_equal "Não informado", css_select("h2#card-artists + p").first.text.strip
  end

  test "an unknown card id answers 404 with the pt-BR page, not public/404.html (CAT-18)" do
    get "/cards/999999"

    assert_response :not_found
    assert_select "title", text: "Carta não encontrada"
    assert_select "h1", text: "Carta não encontrada"
    assert_select "p", text: "Não existe uma carta com esse identificador."
    assert_select "a[href=?]", cards_path, text: "Voltar ao catálogo"
    assert_no_match(/The page you were looking for/, response.body)
  end

  test "a non-numeric card id answers 404 with the same page (CAT-18)" do
    get "/cards/abc"

    assert_response :not_found
    assert_select "h1", text: "Carta não encontrada"
  end

  test "the layout links to the catalog on public pages, in pt-BR (CAT-19)" do
    get root_path

    assert_select "body > nav a[href=?]", cards_path(kind: "crypt"), text: "Cripta"

    get new_session_path

    assert_select "body > nav a[href=?]", cards_path(kind: "crypt"), text: "Cripta"
  end

  test "the card page links to the winning decks that hold it, resolved lines only (TWDA-18)" do
    event = Twda::Event.create!(identity_key: "e", name: "Evento", date: "2022-05-01")
    resolved = Twda::Deck.create!(external_id: "res", event:, name: "Com a carta")
    unresolved = Twda::Deck.create!(external_id: "unres", event:, name: "Sem vínculo")
    [ [ resolved, 200002 ], [ unresolved, nil ] ].each do |deck, card_id|
      deck.deck_cards.create!(card_id:, external_card_id: 200002, kind: "crypt", count: 1, position: 0, printed_name: "Céleste Ancien")
    end

    get card_path(200002)

    assert_response :success
    assert_select "a[href=?]", twda_decks_path(card_id: 200002), text: "Decks vencedores com esta carta"

    get twda_decks_path(card_id: 200002)
    assert_equal [ "Com a carta" ], css_select("tbody td:first-child").map { _1.text.strip }
  end

  test "a key missing from pt-BR.yml raises in test instead of rendering a placeholder (CAT-19)" do
    assert_raises(I18n::MissingTranslationData) { ActionController::Base.helpers.t("cards.index.no_such_key") }
  end

  test "LAY-38 the card page draws the KRCG svgs of its type and disciplines beside their names" do
    get card_path(100003)

    assert_select ".card-detail-badges > .badge", text: "Combat" do
      assert_select "svg[data-krcg='icon/combat'][aria-hidden=true]", 1
    end
    assert_equal %w[disc/inf/spi disc/inf/ani].sort,
                 css_select(".card-disciplines .discipline-chip svg[aria-hidden=true]").map { _1["data-krcg"] }.sort
    assert_select ".icon--discipline", 0
  end

  test "LAY-38 the library filters draw a svg on each type and discipline chip" do
    get cards_path(kind: "library")

    { "Combat" => "icon/combat", "Action" => "icon/action" }.each do |type, file|
      assert_select "input[name='types[]'][value=?] + label.btn", type, text: type do
        assert_select "svg[data-krcg=?][aria-hidden=true]", file, 1
      end
    end
    assert_select "span.discipline-chip label.btn", text: /Animalism/ do
      assert_select "svg[data-krcg='disc/inf/ani']", 1
    end
    assert_select ".icon--discipline", 0
  end

  test "LAY-38 a double type shows both svgs and names in one result row, a type without a svg only its name" do
    card = Card.create!(id: 100_091, kind: :library, name: "Aaa Double", card_type: "Action/Combat")
    card.card_card_types.create!(card_type: CardType.find_or_create_by!(name: "Action"))
    card.card_card_types.create!(card_type: CardType.find_or_create_by!(name: "Combat"))

    get cards_path(kind: "library")

    assert_equal 1, listed_names.count("Aaa Double")
    cell = css_select("tbody tr").find { _1.at_css("td a").text == "Aaa Double" }.at_css("td:nth-child(2)")
    assert_equal "Action/Combat", cell.text.strip
    assert_equal %w[icon/action icon/combat], cell.css("svg[aria-hidden=true]").map { _1["data-krcg"] }

    get cards_path(kind: "crypt")

    assert_select "tbody tr td:nth-child(2)", text: "Vampire"
    assert_select "tbody tr td:nth-child(2) svg", 0
  end
end
