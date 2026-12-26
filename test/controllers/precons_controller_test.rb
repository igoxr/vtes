require "test_helper"

class PreconsControllerTest < ActionDispatch::IntegrationTest
  setup { assert import_catalog_fixture.success? }

  def rows(selector) = css_select(selector).map { |row| row.css("td").map { _1.text.squish } }

  test "the listing shows every loaded bundle/precon by label and links to its detail (LRF-08)" do
    get precons_path

    assert_response :success
    assert_select "h1", "Bundles e precons"
    labels = css_select("tbody tr td:first-child a").to_h { [ _1.text.squish, _1["href"] ] }
    assert_equal Precon.count, labels.size
    assert_equal 15, labels.size
    assert_equal "/precons/httb-psal", labels.fetch("Heirs to the Blood · PSal")
    assert_equal "/precons/kot-b", labels.fetch("Keepers of Tradition · B")
    assert_not labels.keys.any? { _1.include?("DTC") || _1.end_with?(" · C") }, "rarity and print-on-demand codes are not products"
    assert_includes rows("tbody tr"), [ "Heirs to the Blood · PSal", "Heirs to the Blood", "03/02/2010", "1", "2" ]
  end

  test "the listing and the main nav link to the precons page (LRF-08)" do
    get root_path

    assert_select "body > nav a[href='#{precons_path}']", "Precons"
    assert_select "#sidebar a[href='#{precons_path}']", "Precons"
  end

  test "a product shows its crypt and library cards with the source quantities (LRF-09)" do
    get precon_path("httb-psal")

    assert_response :success
    assert_select "h1", "Heirs to the Blood · PSal"
    assert_select "h2#precon-crypt", "Cripta [1]"
    assert_select "h2#precon-library", "Biblioteca [2]"
    crypt, library = %w[crypt library].map { |kind| css_select("section[aria-labelledby=precon-#{kind}] ul.deck-detail-list li").map { _1.text.squish } }
    assert_equal [ "1x Nameless Wanderer Cap. 2 G3 Vampire" ], crypt
    assert_equal [ "2x Abbot Action Modifier Reaction PSal" ], library
    assert_select "a[href='#{card_path(Card.find(100002))}']", "Abbot"
  end

  test "a product with only one kind of card omits the other section (LRF-09)" do
    get precon_path("kot-b")

    assert_select "h2#precon-crypt", "Cripta [2]"
    assert_select "h2#precon-library", count: 0
  end

  # A full TWDA deck: event with every field, score, one resolved and one unresolved line.
  def twda_deck(external_id = "lrf", score: true, player: "Ana")
    event = Twda::Event.create!(identity_key: "ev-#{external_id}", name: "Torneio LRF", date: "2022-05-01", place: "Lisboa")
    scores = score ? { score_round_gw: 2, score_round_vp: 7.5, score_finals_vp: 3.0, score_win: true } : {}
    Twda::Deck.create!(external_id:, event:, name: "Deck LRF", player:, comment: "nota", **scores).tap do |deck|
      deck.deck_cards.create!(card_id: 200006, external_card_id: 200006, kind: "crypt", count: 2, position: 0, printed_name: "Nameless Wanderer", card_types: "Vampire")
      deck.deck_cards.create!(external_card_id: 999_999, kind: "library", count: 3, position: 1, printed_name: "Ghost Card",
                              card_types: "Action Modifier/Reaction", comment: "boa")
    end
  end

  # The structure the shared deck detail renders: heading, badges' labels, summary labels, list headings.
  def detail_structure
    { heading: css_select(".deck-detail > .deck-detail-header > .card-detail-heading > h1").size,
      badges: css_select(".deck-detail .card-detail-badges > .badge .deck-detail-badge-label").map(&:text),
      summary: css_select(".deck-detail > .deck-detail-header > .deck-detail-cards dl.deck-detail-summary > .card-attribute > dt").any?,
      lists: css_select(".deck-detail > section ul.deck-detail-list").size }
  end

  test "TWDA and precon details render through the same deck detail component (LRF-14)" do
    deck = twda_deck

    get precon_path("httb-psal")
    precon = detail_structure
    get twda_deck_path(deck)
    twda = detail_structure

    assert_equal [ 1, 2 ], [ precon[:heading], precon[:lists] ]
    assert_equal [ 1, 2 ], [ twda[:heading], twda[:lists] ]
    assert twda[:summary]
    assert_not precon[:summary]
    assert_equal [ "Expansão", "Código", "Cripta", "Biblioteca" ], precon[:badges]
    assert_equal [], twda[:badges]
    assert_select ".deck-detail-subtitle", "Pilotado por Ana · Cripta 2 · Biblioteca 3"
    assert_select ".deck-detail h2 ~ ul.deck-detail-list li", text: "2x Nameless Wanderer Cap. 2 G3 Hecata Vampire"
  end

  test "a precon header shows Expansão, Código and the crypt and library totals; date, back and card links stay (LRF-15)" do
    get precon_path("httb-psal")

    assert_equal [ "Expansão Heirs to the Blood", "Código PSal", "Cripta 1", "Biblioteca 2" ], css_select(".card-detail-badges > .badge").map { _1.text.squish }
    assert_select ".deck-detail-kicker span", "Lançamento em 03/02/2010"
    assert_select ".page-bar nav[aria-label=Trilha] a[href=?]", precons_path, text: "Precons"
    assert_select ".deck-detail-list a[href=?]", card_path(Card.find(100002)), text: "Abbot"
    assert_select ".deck-detail-list a[href=?]", card_path(Card.find(200006)), text: "Nameless Wanderer"
  end

  test "a TWDA header shows Evento, Jogador, Resultado and totals; the summary, links and copy stay (LRF-16)" do
    deck = twda_deck

    get twda_deck_path(deck)

    assert_equal [ "2 GW · 7.5 VP · final 3.0 VP · vencedor", "TWDA · Torneio LRF", "Sem estratégia definida" ],
                 css_select(".deck-detail-kicker .badge").map { _1.text.squish }
    assert_select ".deck-detail-subtitle", "Pilotado por Ana · Cripta 2 · Biblioteca 3"
    summary = css_select(".deck-detail-summary dt").map(&:text)
    %w[Data Local Arquétipo].each { assert_includes summary, _1 }
    assert_select ".deck-detail-summary dd a[href=?]", twda_decks_path(clan: Twda::DeckSearch::NO_CLAN)
    assert_select "h2", "Comentário do deck"
    assert_select ".page-bar nav[aria-label=Trilha] a[href=?]", twda_decks_path, text: "Decks Vencedores"
    assert_select ".page-bar a.btn[href=?]", new_twda_deck_copy_path(deck)
    assert_select ".deck-detail-list a[href=?]", card_path(Card.find(200006))
  end

  test "list lines keep count, name, links, unresolved names, comments and types as badges, with no clan or sect (LRF-17)" do
    get twda_deck_path(twda_deck)

    lines = css_select(".deck-detail-list li").map { _1.text.squish }
    assert_equal [ "2x Nameless Wanderer Cap. 2 G3 Hecata Vampire", "3x Ghost Card não resolvida Action Modifier Reaction — boa" ], lines
    assert_equal [ "Vampire", "Action Modifier", "Reaction" ], css_select(".deck-detail-list .badge").map { _1.text.strip }
    assert_select ".deck-detail-list a", 1
    assert_no_match(/Independent|Camarilla/, css_select(".deck-detail-list").map(&:text).join)
    # LAY-25 brought the clan to the resolved crypt lines, and only to them.
    assert_no_match(/Hecata/, css_select(".deck-detail-section--library .deck-detail-list").map(&:text).join)
  end

  test "a field the source did not give leaves no badge and no value (LRF-18)" do
    deck = twda_deck("bare", score: false, player: nil)

    get twda_deck_path(deck)

    assert_equal [ "TWDA · Torneio LRF", "Sem estratégia definida" ], css_select(".deck-detail-kicker .badge").map { _1.text.squish }
    assert_select ".deck-detail-subtitle", "Cripta 2 · Biblioteca 3"
    assert_no_match(/Resultado|Jogador|GW|vencedor/, css_select(".deck-detail").map(&:text).join)

    get precon_path("kot-b")
    assert_equal [ "Expansão", "Código", "Cripta" ], css_select(".card-detail-badges > .badge .deck-detail-badge-label").map(&:text)
  end

  test "an unknown product answers not found" do
    get precon_path("v5-dtc")

    assert_response :not_found
    assert_select "h1", "Produto não encontrado"
  end

  test "LAY-38 the precon lines draw the KRCG svg of each card type" do
    get precon_path("httb-psal")

    types = css_select(".deck-detail-type")
    assert_not_empty types
    types.each do |badge|
      expected = Components::KrcgIconComponent::CARD_TYPE_FILES[badge.text.strip]
      assert_equal Array(expected).map { "icon/#{_1}" }, badge.css("svg[aria-hidden=true]").map { _1["data-krcg"] }, badge.text
    end
    assert_select ".deck-detail-type svg[data-krcg^='icon/']"
  end

  # Two more copies of a second vampire, so the average is not a whole number and two clans show.
  def widen_httb_crypt
    card = Card.create!(id: 900_500, kind: :crypt, name: "Zelda Zed", card_type: "Vampire", capacity: 8, crypt_group: "6")
    card.clans << Clan.find_or_create_by!(name: "Aardvark")
    card.card_disciplines.create!(discipline: Discipline.find_or_create_by!(abbrev: "pot") { _1.name = "Potence" }, level: "superior")
    Precon.find_by!(slug: "httb-psal").precon_cards.create!(card:, quantity: 2)
    card
  end

  test "LAY-03 the precon detail shows the header, then the crypt and then the library" do
    get precon_path("httb-psal")

    blocks = css_select(".deck-detail > .deck-detail-header > div.card-detail-heading, .deck-detail > section > h2").map { _1["id"] || _1["class"] }
    assert_equal [ "card-detail-heading", "precon-crypt", "precon-library" ], blocks
  end

  test "LAY-04 the header shows the kind, release, clans and badges, and the capacity with a decimal comma" do
    widen_httb_crypt

    get precon_path("httb-psal")

    nameless = Card.find(200006)
    clans = [ "Aardvark", *nameless.clans.map(&:name) ]
    average = format("%.2f", (nameless.capacity + 16) / 3.0).tr(".", ",")
    assert_select ".deck-detail-kicker .badge", "Deck Pré-Construído"
    assert_select ".deck-detail-kicker span", "Lançamento em 03/02/2010"
    assert_select ".card-detail-heading > h1", "Heirs to the Blood · PSal"
    assert_select ".deck-detail-subtitle", clans.join(", ")
    assert_equal [ "Expansão Heirs to the Blood", "Código PSal", "Cripta 3", "Biblioteca 2" ], css_select(".card-detail-badges > .badge").map { _1.text.squish }
    assert_select ".deck-detail-section--crypt dd", text: /\A#{average}Min #{[ nameless.capacity, 8 ].min} · Máx #{[ nameless.capacity, 8 ].max}\z/
  end

  test "LAY-05 card links and the breadcrumb keep their destinations, and a missing release date leaves nothing" do
    get precon_path("httb-psal")

    assert_select ".page-bar nav[aria-label=Trilha] a[href=?]", precons_path, text: "Precons"
    assert_select ".deck-detail-list a[href=?]", card_path(Card.find(100002)), text: "Abbot"
    assert_select ".deck-detail-list a[href=?]", card_path(Card.find(200006)), text: "Nameless Wanderer"

    Precon.find_by!(slug: "httb-psal").card_set.update!(release_date: nil)
    get precon_path("httb-psal")

    assert_select ".deck-detail-kicker .badge", "Deck Pré-Construído"
    assert_no_match(/Lançamento/, css_select(".deck-detail").text)
  end

  test "LAY-22 the crypt has its description and summaries, and the header searches and jumps to the sections" do
    widen_httb_crypt

    get precon_path("httb-psal")

    assert_select "h2#precon-crypt", "Cripta [3]"
    assert_select ".deck-detail-description", text: /\A2 vampiros únicos · Grupos .*G6 · Aardvark/
    assert_equal [ "Total", "Capacidade Média", "Disciplinas Base" ], css_select(".deck-detail-section--crypt dt").map(&:text)
    assert_select ".deck-detail-section--crypt dd", text: /\A3 cartas2 únicas · 66,7%\z/
    assert_select ".deck-detail-section--crypt dd svg[data-krcg=?]", "disc/inf/pot"
    assert_select "form#deck-filter[method=get][action=?] input[name=q][placeholder=?]", precon_path("httb-psal"), "Filtrar carta no deck..."
    assert_select "#deck-filter a.btn[href=?]", "#precon-crypt", text: "Ir para Cripta [3]"
    assert_select "#deck-filter a.btn[href=?]", "#precon-library", text: "Ir para Biblioteca [2]"
  end

  test "LAY-22 a search narrows the lists by name, and one without results keeps both sections and their totals" do
    widen_httb_crypt

    get precon_path("httb-psal", q: "zelda")

    assert_equal [ "2x Zelda Zed Cap. 8 G6 Vampire" ], css_select(".deck-detail-list li").map { _1.text.squish }
    assert_select "input[name=q][value=?]", "zelda"

    get precon_path("httb-psal", q: "nada disso")

    assert_select "h2#precon-crypt", "Cripta [3]"
    assert_select "h2#precon-library", "Biblioteca [2]"
    assert_select ".deck-detail-section .deck-detail-empty", text: "Nenhuma carta encontrada.", count: 2
    assert_select ".deck-detail-list", 0
    assert_select ".deck-detail-section--crypt dt", 3
  end

  test "LAY-23 the library has its summaries, the distribution and a pill per type" do
    get precon_path("httb-psal")

    assert_select ".deck-detail-section--library .deck-detail-description", "2 cópias totais · 1 carta distinta · 2 categorias"
    assert_equal [ "Composição", "Foco Principal", "Suporte & Economia" ], css_select(".deck-detail-section--library dt").map(&:text)
    assert_equal [ "2 cartas1 única", "Action Modifier2 · 100%", "Reaction2" ], css_select(".deck-detail-section--library dd").map { _1.text.strip }
    assert_select ".deck-detail-bar[role=img] rect", 2
    assert_equal [ "Todos 2", "Action Modifier 2 100%", "Reaction 2 100%" ], css_select(".deck-detail-distribution label").map { _1.text.squish }
    assert_select ".deck-detail-distribution input[name=type][form=deck-filter]", 3
    assert_select ".deck-detail-list li", 2
  end

  test "LAY-23 the type pill filters the library only, and the mode is chosen by the address" do
    get precon_path("httb-psal")

    assert_select "input[name=view][value=grouped][checked]"
    assert_select ".deck-detail-group", text: "Action Modifier [2] 100% da biblioteca"

    get precon_path("httb-psal", view: "flat", type: "Reaction")

    assert_select "input[name=view][value=flat][checked]"
    assert_select "input[name=type][value=Reaction][checked]"
    assert_select ".deck-detail-group", 0
    assert_equal [ "1x Nameless Wanderer Cap. 2 G3 Vampire", "2x Abbot Action Modifier Reaction PSal" ], css_select(".deck-detail-list li").map { _1.text.squish }

    get precon_path("httb-psal", type: "Master")

    assert_select ".deck-detail-section--library .deck-detail-empty", "Nenhuma carta encontrada."
    assert_select ".deck-detail-list li", 1

    get precon_path("httb-psal", view: "outro")

    assert_select "input[name=view][value=grouped][checked]"
  end

  test "LAY-39 each card line of the detail opens a preview, with no image request outside the app" do
    get precon_path("httb-psal")

    assert_select ".deck-detail-list button.deck-card-preview-toggle", 2
    assert_select "template[id^=card-preview-template-]", 2
    assert_select ".deck-detail-list img", 0
    assert_select "[src*='krcg.org'], [href*='krcg.org']", 0
  end

  test "LAY-99 the magnifier is a filled submit button inside the search field, named and sending the form" do
    get precon_path("httb-psal")

    assert_select "form#deck-filter[role=search][method=get] .deck-detail-search" do
      assert_select "button.btn.btn-secondary.deck-detail-search-button[type=submit][aria-label=?][title=?] > svg.icon-search", "Filtrar", "Filtrar"
      assert_select "input[type=search][name=q].form-control", 1
    end
  end

  test "LAY-100 the preview button of a precon line is its own flex item after the link, not an overlay" do
    get precon_path("httb-psal")

    assert_select ".deck-detail-list li .deck-line-name > a + button.deck-card-preview-toggle", 2
    assert_select ".deck-detail-list .deck-line-code", minimum: 1
  end

  test "LAY-103 and LAY-104 a precon line keeps the Nx count first and no owner arrangement or stepper" do
    get precon_path("httb-psal")

    assert_select "li.deck-line--owner, .deck-line-stepper, .deck-line-controls", 0
    css_select(".deck-detail-list li.deck-line").each { assert_equal "deck-line-count", _1.element_children.first["class"].split.first }
  end

  test "LAY-22 a precon crypt line shows the capacity, the disciplines as KRCG chips and the group, without the clan" do
    card = Card.find(200006)
    card.card_disciplines.destroy_all
    card.card_disciplines.create!(discipline: Discipline.find_or_create_by!(abbrev: "pot") { _1.name = "Potence" }, level: "superior")

    get precon_path("httb-psal")

    assert_select ".deck-detail-section--crypt .deck-line-capacity", "Cap. 2"
    assert_select ".deck-detail-section--crypt .deck-line-group", "G3"
    assert_select ".deck-detail-section--crypt .deck-chip.deck-chip--superior svg[data-krcg='disc/sup/pot'][aria-label]", 1
    assert_select ".deck-detail-section--crypt .deck-line-clan", 0
  end

  test "LAY-131 and LAY-132 the precon has the same three modes, unknown ones fall to the default and the type is kept" do
    get precon_path("httb-psal", view: "banner", type: "Reaction")

    assert_select ".deck-detail.deck-detail--banner"
    assert_select "input[name=view][value=banner][checked]"
    assert_select "input[name=type][value=Reaction][checked]"
    assert_equal [ "Agrupada por Tipo", "Lista Única Original", "Faixas Ilustradas (VTES)" ], css_select("label[for^=deck-view-]").map { _1.text.squish }
    assert_select ".deck-detail-boxes .deck-detail-box", 1
    assert_select ".deck-detail-section--library button.deck-card-preview-toggle", minimum: 1

    [ "tactical", "nope" ].each do |value|
      get precon_path("httb-psal", view: value)
      assert_select ".deck-detail.deck-detail--grouped"
      assert_select "input[name=view][value=grouped][checked]"
    end
  end

  test "LAY-126 the precon library uses the shared group and line markup, with no owner controls" do
    get precon_path("httb-psal")

    assert_select "section.deck-detail-section--library > .deck-detail-boxes > .deck-detail-box > h3.deck-detail-group + ul.deck-detail-list > li.deck-line", minimum: 1
    assert_select "section.deck-detail-section--library li.deck-line--owner", 0
  end

  test "LAY-23 the grouped library has one panel per type with its share, the set code per line and a colour per type" do
    get precon_path("httb-psal")

    assert_select ".deck-detail-boxes .deck-detail-box h3.deck-detail-group .deck-type-icon.deck-type--action-modifier svg"
    assert_select ".deck-detail-box .deck-detail-group-share", "100% da biblioteca"
    assert_select ".deck-detail-section--library .deck-line-code", "PSal"
    assert_select "svg.deck-detail-bar rect.deck-type--action-modifier:not([style])"
    assert_select "svg.deck-detail-bar rect.deck-type--reaction"

    get precon_path("httb-psal", view: "flat")

    assert_select ".deck-detail-boxes", 0
  end

  test "LAY-23 a single type stays for screen readers only on a precon line, its icon chip standing for it" do
    get precon_path("httb-psal")

    assert_select ".deck-detail-section--crypt .badge.deck-detail-type.visually-hidden", "Vampire"
    assert_select ".deck-detail-section--library .badge.deck-detail-type:not(.visually-hidden)", 2
  end

  test "LAY-23 the panels, pills and bar follow the capture's type order, not the copies" do
    precon = Precon.find_by!(slug: "httb-psal")
    [ [ 900_601, "Zulu Combat", "Combat", 9 ], [ 900_602, "Alfa Master", "Master", 1 ] ].each do |id, name, type, quantity|
      card = Card.create!(id:, kind: :library, name:, card_type: type)
      card.card_types << CardType.find_or_create_by!(name: type)
      precon.precon_cards.create!(card:, quantity:)
    end

    get precon_path("httb-psal")

    # Abbot's two types: one panel (its first type), a pill and a segment for each.
    assert_equal [ "Master", "Action Modifier", "Combat" ], css_select(".deck-detail-group").map { _1.text.squish[/\A\D+?(?= \[)/] }
    order = [ "Master", "Action Modifier", "Combat", "Reaction" ]
    assert_equal order, css_select(".deck-detail-distribution input[name=type]:not([value=''])").map { _1["value"] }
    assert_equal order.map { "deck-type--#{_1.parameterize}" }, css_select("svg.deck-detail-bar rect").map { _1["class"] }
  end

  test "LAY-89 the preview of a precon line stays open from the link to the panel" do
    get precon_path("httb-psal")

    assert_select ".deck-detail-list a[data-action='mouseenter->card-preview#show focus->card-preview#show mouseleave->card-preview#hide blur->card-preview#hide']", minimum: 1
    assert_select "#card-preview[data-card-preview-target=panel][data-action='mouseenter->card-preview#keep focusin->card-preview#keep mouseleave->card-preview#hide focusout->card-preview#hide']", 1
  end

  test "LAY-85 a line of a precon opens on the image, with the text hidden and the flip button" do
    get precon_path("httb-psal")

    template = Nokogiri::HTML.fragment(css_select("template[id^=card-preview-template-]").find { _1.inner_html.include?("<img") }.inner_html)
    assert_equal 1, template.css("[data-card-preview-target=image] img[src^='/card-images/']").size
    assert_not_nil template.at_css("[data-card-preview-target=text][hidden]")
    button = template.at_css("button[data-action='card-preview#flip']")
    assert_equal [ "Mostrar texto da carta", "Mostrar texto da carta", "false" ], [ button["aria-label"], button["title"], button["aria-pressed"] ]
    assert_not_nil button.at_css("svg.icon-arrow-repeat")
  end
end
