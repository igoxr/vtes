require "test_helper"

class TwdaDecksControllerTest < ActionDispatch::IntegrationTest
  def make_event(name, date = "2022-05-01")
    Twda::Event.create!(name:, date:, identity_key: Twda::Event.identity_key_for(url: nil, name:, date:, place: nil, country_code: nil))
  end

  def make_deck(external_id, name: "Deck #{external_id}", player: "Player #{external_id}", event: nil, date: "2022-05-01",
                clan: nil, label: nil, tags: [], **attrs)
    event ||= make_event("Event #{external_id}", date)
    deck = Twda::Deck.create!(external_id:, name:, player:, event:, archetype_clan: clan, archetype_label: label, **attrs)
    tags.each { deck.archetype_disciplines.create!(discipline_abbrev: _1) }
    deck
  end

  def cells(selector) = css_select(selector).map { _1.text.squish }

  def hrefs(selector) = css_select(selector).map { _1["href"] }

  def query_count
    count = 0
    counter = ->(*, payload) { count += 1 unless %w[SCHEMA TRANSACTION].include?(payload[:name]) }
    ActiveSupport::Notifications.subscribed(counter, "sql.active_record") { yield }
    count
  end

  # --- TWDA-11 / TWDA-17 -----------------------------------------------------

  test "a visitor lists decks with name, event, date, player and archetype (TWDA-11)" do
    make_deck("a1", name: "Saulot Rush", player: "Dante", date: "2022-05-01", clan: "Salubri", label: "Salubri (for)")

    get twda_decks_path

    assert_response :success
    assert_equal [ "Saulot Rush", "Event a1", "01/05/2022", "Dante", "Salubri (for)", "Sem estratégia definida" ], cells("tbody tr td")
    assert_equal [ twda_deck_path("a1") ], hrefs("tbody td:first-child a")
    assert_includes cells("h1"), "Decks vencedores (TWDA)"
  end

  test "default order is date descending and the listing never requires login" do
    make_deck("old", date: "2020-01-01")
    make_deck("new", date: "2023-01-01")

    get twda_decks_path

    assert_response :success
    assert_equal [ "Deck new", "Deck old" ], cells("tbody td:first-child")
  end

  test "an empty deck name shows the pt-BR fallback with the player" do
    make_deck("e1", name: "", player: "Dante")

    get twda_decks_path

    assert_equal [ "Deck sem nome de Dante" ], cells("tbody td:first-child")
  end

  test "a deck without clan shows Sem clã and every label comes from the locale (TWDA-17, TWDA-20)" do
    make_deck("n1")

    get twda_decks_path

    assert_equal "Sem clã", cells("tbody td:nth-child(5)").first
    assert_equal [ "Deck", "Evento", "Data", "Jogador", "Arquétipo", "Estratégia" ], cells("thead th")
    assert_equal [ "1 deck encontrado (Página 1 de 1)" ], cells("p").grep(/encontrado/)
    assert_select "nav a", text: "Vencedores"
  end

  # --- filters ---------------------------------------------------------------

  test "text and filters from the URL return only the expected decks (TWDA-12, 13, 21)" do
    make_deck("v1", name: "Ventrue Press", player: "Ana", date: "2021-03-03", clan: "Ventrue", label: "Ventrue (dom for)", tags: %w[dom for])
    make_deck("t1", name: "Toreador Arts", player: "Bruno", date: "2022-03-03", clan: "Toreador", label: "Toreador (aus)", tags: %w[aus])
    make_deck("x1", name: "No Clan", player: "Caio", date: "2022-04-04")
    names = -> { cells("tbody td:first-child") }

    get twda_decks_path(q: "ventrue")
    assert_equal [ "Ventrue Press" ], names.call
    get twda_decks_path(year: 2022, sort: "name")
    assert_equal [ "No Clan", "Toreador Arts" ], names.call
    get twda_decks_path(clan: "Toreador")
    assert_equal [ "Toreador Arts" ], names.call
    get twda_decks_path(clan: "none")
    assert_equal [ "No Clan" ], names.call
    get twda_decks_path(discipline: "for")
    assert_equal [ "Ventrue Press" ], names.call
    get twda_decks_path(archetype: "Toreador (aus)")
    assert_equal [ "Toreador Arts" ], names.call
    get twda_decks_path(player: "bru")
    assert_equal [ "Toreador Arts" ], names.call
    get twda_decks_path(event: "Event x1")
    assert_equal [ "No Clan" ], names.call
  end

  test "the card name filter lists decks with a resolved line and warns about an unknown card" do
    card = Card.create!(id: 100_001, kind: :library, name: "Abactor", card_type: "Action")
    Card.update_all("name_search = unaccent(name)")
    with = make_deck("c1")
    with.deck_cards.create!(card:, external_card_id: 100_001, kind: "library", count: 1, position: 0, printed_name: "Abactor")
    make_deck("c2")

    get twda_decks_path(card: "abactor")
    assert_equal [ "Deck c1" ], cells("tbody td:first-child")

    get twda_decks_path(card: "Nenhuma")
    assert_response :success
    assert_select "p[role=alert]", text: /Nenhuma carta do catálogo se chama "Nenhuma"/
    assert_select "table", count: 0
  end

  # --- TWDA-14 / TWDA-15 -----------------------------------------------------

  test "form fields return filled with the applied criteria" do
    make_deck("f1", name: "Findme", player: "Ana", date: "2022-01-01", clan: "Ventrue", label: "Ventrue (dom)", tags: %w[dom])

    get twda_decks_path(q: "find", event: "Event", player: "Ana", year: 2022, clan: "Ventrue", discipline: "dom", card_id: 7, sort: "player")

    assert_select "input[name=q][value=find]"
    assert_select "input[name=event][value=Event]"
    assert_select "input[name=player][value=Ana]"
    assert_select "select[name=year] option[selected][value='2022']"
    assert_select "select[name=clan] option[selected][value=Ventrue]"
    assert_select "select[name=discipline] option[selected][value=dom]"
    assert_select "select[name=sort] option[selected][value=player]"
    assert_select "input[type=hidden][name=card_id][value='7']"
  end

  test "page and sort links keep every criterion (TWDA-14, 15)" do
    event = make_event("Big")
    51.times { |i| make_deck(format("d%02d", i), name: "Ventrue #{i}", event:, player: "Ana") }

    get twda_decks_path(q: "ventrue", player: "ana", sort: "name")

    assert_equal [ "Página 1 de 2" ], cells("p").filter_map { _1[/Página \d+ de \d+/] }
    next_link = css_select("nav").last.css("a").map { _1["href"] }.sole
    assert_equal({ "q" => "ventrue", "player" => "ana", "sort" => "name", "page" => "2" }, Rack::Utils.parse_query(URI(next_link).query))

    sort_links = hrefs("thead th a")
    assert(sort_links.all? { Rack::Utils.parse_query(URI(_1).query).values_at("q", "player") == %w[ventrue ana] })
    assert_equal %w[date event player], sort_links.map { Rack::Utils.parse_query(URI(_1).query)["sort"] }.sort
    assert(sort_links.none? { Rack::Utils.parse_query(URI(_1).query).key?("page") })

    get next_link
    assert_response :success
    assert_equal 1, cells("tbody tr").size
    assert_select "nav a", text: "Anterior"
  end

  test "no results show the pt-BR empty state" do
    make_deck("z1")

    get twda_decks_path(q: "inexistente")

    assert_response :success
    assert_match "Nenhum deck vencedor encontrado", response.body
    assert_select "table", count: 0
  end

  test "a page past the last one explains it and links to the last page" do
    make_deck("p1")

    get twda_decks_path(page: 9)

    assert_response :success
    assert_match "além do último resultado", response.body
    assert_select "a", text: "Ir para a última página"
  end

  # --- robustness ------------------------------------------------------------

  test "invalid page, sort, year and NUL bytes fall back to the defaults with 200" do
    make_deck("r1")

    get twda_decks_path(page: -1, sort: "x", year: "abc")
    assert_response :success
    assert_equal [ "Deck r1" ], cells("tbody td:first-child")

    get twda_decks_path(q: "a\0b")
    assert_response :success
    get twda_decks_path(page: "1\0")
    assert_response :success
  end

  test "a signed-in user sees the authenticated layout" do
    make_deck("s1")

    get twda_decks_path
    assert_select "nav a", text: "Meus decks", count: 0

    sign_in_as users(:one)
    get twda_decks_path
    assert_select "nav a", text: "Meus decks"
    assert_select "#sidebar [aria-labelledby=sidebar-inventory] a", text: "Meus decks"
    assert_select "body > nav #account-menu a.dropdown-item", text: "Meus decks"
  end

  test "the number of queries does not grow with the number of decks" do
    3.times { |i| make_deck("q#{i}", clan: "Ventrue", label: "Ventrue (dom)", tags: %w[dom]) }
    get twda_decks_path
    few = query_count { get twda_decks_path }

    20.times { |i| make_deck("w#{i}", clan: "Ventrue", label: "Ventrue (dom)", tags: %w[dom]) }
    many = query_count { get twda_decks_path }

    assert_equal few, many
  end

  # --- strategy category (STRAT-06) ---------------------------------------------

  test "STRAT-06 the list shows the strategy apart from the archetype and filters by it" do
    reset_strategy_config!
    make_deck("b1", name: "Bleeder", date: "2022-01-03", clan: "Ventrue", label: "Ventrue (dom)", auto_strategy: strategy("bleed"))
    make_deck("v1", name: "Voter", date: "2022-01-02", auto_strategy: strategy("vote"))
    make_deck("n1", name: "Unclassified", date: "2022-01-01")
    row = ->(name) { css_select("tbody tr").map { |tr| tr.css("td").map { _1.text.squish } }.find { _1.first == name } }

    get twda_decks_path
    assert_equal [ "Bleeder", "Voter", "Unclassified" ], cells("tbody td:first-child")
    assert_equal [ "Ventrue (dom)", "Bleed" ], row.call("Bleeder").last(2)
    assert_equal [ "Sem clã", "Sem estratégia definida" ], row.call("Unclassified").last(2)

    get twda_decks_path(strategy: "bleed")
    assert_equal [ "Bleeder" ], cells("tbody td:first-child")
    assert_select "select[name=strategy] option[selected][value=bleed]"
    assert_equal [ "1 deck encontrado (Página 1 de 1)" ], cells("p").grep(/encontrado/)

    get twda_decks_path(strategy: "none")
    assert_equal [ "Unclassified" ], cells("tbody td:first-child")

    get twda_decks_path(strategy: "bleed", clan: "Ventrue")
    assert_equal [ "Bleeder" ], cells("tbody td:first-child")
  end

  test "STRAT-06 the strategy select lists every configured strategy by name, admin-created ones included, plus none" do
    reset_strategy_config!
    Strategy.create!(key: "swarm", name: "Swarm", kind: "score", min_points: 5, ratio_threshold: 0.1, tie_break_position: 5)

    get twda_decks_path

    assert_equal [ "Todos", "Sem estratégia definida", "Bleed", "Combo", "Rush", "Swarm", "Toolbox", "Vote", "Wall" ],
                 cells("select[name=strategy] option")
    assert_equal [ "", "none", "bleed", "combo", "rush", "swarm", "toolbox", "vote", "wall" ],
                 css_select("select[name=strategy] option").map { _1["value"] }
    assert_equal [ "Estratégia" ], cells("label[for=strategy]")
  end

  # --- show (T13) --------------------------------------------------------------

  def add_line(deck, position, external_card_id, card: nil, count: 1, kind: "library", **attrs)
    deck.deck_cards.create!({ card:, external_card_id:, kind:, count:, position:, printed_name: "Printed #{external_card_id}" }.merge(attrs))
  end

  def full_deck
    country = Twda::Country.create!(code: "PT", name: "Portugal", flag: "🇵🇹")
    event = Twda::Event.create!(identity_key: "full", name: "Torneio Completo", date: "2022-05-01", end_date: "2022-05-02", place: "Lisboa",
                                format: "Standard", url: "https://example.test/evento", online: false, finals: true, players_count: 20,
                                rounds: 3, country:)
    make_deck("full", name: "Deck Completo", player: "Ana", event:, author: "Autor X", comment: "linha um\nlinha dois",
              clan: "Ventrue", label: "Ventrue (dom for)", tags: %w[for dom], score_round_gw: 2, score_round_vp: 7.5,
              score_finals_vp: 3.0, score_win: true)
  end

  test "the page shows each line with quantity, source label, comment and status (TWDA-16, 18)" do
    resolved = Card.create!(id: 100_001, kind: :library, name: "Abactor", card_type: "Action")
    deck = make_deck("l1")
    add_line(deck, 0, 100_001, card: resolved, count: 2, printed_name: "Abactor", suffix: "(Adv)", card_types: "Action/Reaction", comment: "boa")
    add_line(deck, 1, 999_999, count: 1, printed_name: "Ghost Card")
    add_line(deck, 2, 200_001, kind: "crypt", count: 3, printed_name: "Alan Sovereign")

    get twda_deck_path("l1")

    assert_response :success
    assert_equal [ "Cripta [3]", "Biblioteca [3]" ], cells(".deck-detail-section > h2")
    items = cells(".deck-detail-list li")
    assert_includes items, "2x Abactor (Adv) Action Reaction — boa"
    assert_equal [ "Action", "Reaction" ], cells(".deck-detail-list li .badge")
    assert_includes items, "1x Ghost Card não resolvida"
    assert_includes items, "3x Alan Sovereign não resolvida"
    assert_equal [ card_path(resolved) ], hrefs(".deck-detail-list li a")
    assert_equal 2, items.count { _1.include?("não resolvida") }
  end

  test "LAY-121 the author's comment is a paragraph marked to keep the reading limit" do
    full_deck
    get twda_deck_path("full")

    assert_select "p.deck-detail-comment", 1
  end

  test "a full deck shows every metadata label and the comment as escaped text with line breaks (TWDA-05)" do
    full_deck.update!(comment: "<script>alert(1)</script>\nsegunda")

    get twda_deck_path("full")

    assert_response :success
    labels = cells("dt")
    %w[Evento Data Local País Formato Online Jogadores Rodadas Jogador Autor Arquétipo].each { assert_includes labels, _1 }
    assert_includes labels, "Vitórias de jogo nas rodadas"
    assert_includes labels, "Vencedor do torneio"
    assert_equal "01/05/2022 – 02/05/2022", css_select("dd")[labels.index("Data")].text.squish
    assert_equal "🇵🇹 Portugal", css_select("dd")[labels.index("País")].text.squish
    assert_equal "7.5", css_select("dd")[labels.index("Pontos de vitória nas rodadas")].text.squish
    assert_select "dd a[href='https://example.test/evento']"
    assert_includes response.body, "&lt;script&gt;alert(1)&lt;/script&gt;<br>segunda"
    assert_not_includes response.body, "<script>alert(1)"
  end

  test "a deck with null country, score, end date, url, author and comment renders without those labels (TWDA-05)" do
    make_deck("min", author: "", comment: "")
    add_line(Twda::Deck.find_by!(external_id: "min"), 0, 1)

    get twda_deck_path("min")

    assert_response :success
    labels = cells("dt")
    %w[País Autor Endereço\ do\ evento Local Formato Online].each { assert_not_includes labels, _1 }
    assert_not_includes labels, "Pontos de vitória na final"
    assert_not_includes labels, "Vencedor do torneio"
    assert_no_match(/Data final|Comentário do deck/, response.body)
    assert_equal 1, cells("dt").count("Data")
  end

  test "only an http(s) event URL becomes a link; other schemes show as text (G-01)" do
    {
      "javascript:alert(1)" => false, "JAVASCRIPT:alert(1)" => false, "data:text/html,x" => false, "ftp://example.test/x" => false,
      "https://example.test/ok" => true, "http://example.test/ok" => true
    }.each do |url, linked|
      deck = make_deck("u#{url.hash.abs}")
      deck.event.update!(url:)

      get twda_deck_path(deck)

      assert_response :success
      assert_equal linked, css_select("dd a").any? { _1["href"] == url }, url
      assert_empty css_select("a").select { _1["href"].to_s.match?(/\Ajavascript:/i) }, url
      assert_equal url, css_select("dd").map { _1.text.squish }.find { _1 == url }, "the URL stays visible as text: #{url}"
    end
  end

  test "a null archetype shows Sem clã linking to the filter; an archetype shows filter links (TWDA-20)" do
    make_deck("none1")
    get twda_deck_path("none1")
    assert_select "dd a[href='#{twda_decks_path(clan: "none")}']", text: "Sem clã"

    full_deck
    get twda_deck_path("full")
    assert_select "dd a[href='#{twda_decks_path(archetype: "Ventrue (dom for)")}']", text: "Ventrue (dom for)"
    assert_select "dd a[href='#{twda_decks_path(clan: "Ventrue")}']"
    assert_select "dd a[href='#{twda_decks_path(discipline: "dom")}']"
    assert_select "dd a[href='#{twda_decks_path(discipline: "for")}']"
  end

  test "STRAT-04 the detail shows the strategy in its own row and keeps the archetype row and links" do
    reset_strategy_config!
    full_deck.update!(auto_strategy: strategy("bleed"))
    make_deck("plain", clan: "Ventrue", label: "Ventrue (dom for)")

    get twda_deck_path("full")

    labels = cells("dt")
    dd = ->(label) { css_select("dd")[labels.index(label)].text.squish }
    assert_not_includes labels, "Estratégia"
    assert_equal "Bleed", css_select(".deck-detail-kicker .badge").last.text.squish
    assert_equal "Ventrue (dom for) | Ventrue dom for", dd.call("Arquétipo")
    assert_select "dd a[href='#{twda_decks_path(archetype: "Ventrue (dom for)")}']", text: "Ventrue (dom for)"

    get twda_deck_path("plain")
    assert_equal "Sem estratégia definida", css_select(".deck-detail-kicker .badge").last.text.squish

    get twda_decks_path(archetype: "Ventrue (dom for)")
    assert_equal [ "Deck Completo", "Deck plain" ], cells("tbody td:first-child").sort
  end

  test "STRAT-14 a non-admin sees the corrected category with the corrigida badge, without the admin or the history" do
    reset_strategy_config!
    admin = users(:one)
    admin.grant_role!("admin")
    deck = make_deck("c1", auto_strategy: strategy("bleed"))
    Strategy::Correction.set!(deck, "vote", actor: admin)
    make_deck("c2", auto_strategy: strategy("bleed"))

    [ nil, users(:two) ].each do |viewer|
      sign_in_as viewer if viewer
      get twda_deck_path("c1")

      assert_response :success
      assert_equal [ "Vote", "corrigida" ], css_select(".deck-detail-kicker .badge").map { _1.text.squish }.last(2)
      assert_select ".deck-detail-kicker .badge", text: "corrigida"
      assert_not_includes response.body, admin.username
      assert_empty css_select("#twda-strategy-audits")
      assert_no_match(/Histórico de correções|criada/, response.body)
    end

    get twda_deck_path("c2")
    assert_equal "Bleed", css_select(".deck-detail-kicker .badge").last.text.squish
    assert_select ".deck-detail-kicker .badge", text: "corrigida", count: 0
  end

  test "an unknown external id is a pt-BR 404" do
    get twda_deck_path("nope")

    assert_response :not_found
    assert_select "h1", text: "Deck não encontrado"
  end

  test "an empty name shows the fallback title" do
    make_deck("blank", name: "", player: "Dante")

    get twda_deck_path("blank")

    assert_select "h1", text: "Deck sem nome de Dante"
  end

  test "show does not issue a query per line" do
    deck = make_deck("many")
    cards = (1..3).map { |i| Card.create!(id: 100_000 + i, kind: :library, name: "C#{i}", card_type: "Action") }
    cards.each_with_index { |card, i| add_line(deck, i, card.id, card:) }
    get twda_deck_path("many")
    few = query_count { get twda_deck_path("many") }

    (4..30).each { |i| add_line(deck, i, 100_000 + i, card: Card.create!(id: 100_000 + i, kind: :library, name: "C#{i}", card_type: "Action")) }
    many = query_count { get twda_deck_path("many") }

    assert_equal few, many
  end

  test "LAY-38 the archive deck page draws the svgs of the archetype disciplines and line types" do
    deck = make_deck("k1", clan: "Salubri", label: "Salubri (for jud)", tags: %w[jud for])
    deck.deck_cards.create!(count: 2, printed_name: "Second Tradition", card_types: "Action/Reaction", kind: "library", position: 0, external_card_id: 1)

    get twda_deck_path(deck)

    { "for" => "disc/inf/for", "jud" => "disc/inf/jus" }.each do |abbrev, file|
      assert_select ".deck-detail-summary a[href=?]", twda_decks_path(discipline: abbrev), text: abbrev do
        assert_select "svg[data-krcg=?][aria-hidden=true]", file, 1
      end
    end
    assert_select "ul.deck-detail-list li", 1
    assert_equal %w[icon/action icon/reaction], css_select(".deck-detail-type svg[aria-hidden=true]").map { _1["data-krcg"] }
  end

  test "LAY-38 the archive list keeps a text select and draws each archetype discipline in the column" do
    make_deck("k1", clan: "Salubri", label: "Salubri (aus for)", tags: %w[for aus])

    get twda_decks_path

    assert_select "select[name=discipline] option[value=aus]", text: "aus"
    assert_select "select[name=discipline] svg", 0
    cell = css_select("tbody tr td:nth-child(5)").first
    assert_equal "Salubri (aus for)", cell.text.squish
    assert_equal %w[disc/inf/aus disc/inf/for], cell.css("svg[aria-hidden=true]").map { _1["data-krcg"] }
  end

  def full_deck_with_lines
    full_deck.tap do |deck|
      crypt = Card.create!(id: 200_900, kind: :crypt, name: "Alan", card_type: "Vampire", capacity: 5)
      library = Card.create!(id: 100_900, kind: :library, name: "Abactor", card_type: "Action")
      add_line(deck, 0, 200_900, card: crypt, count: 2, kind: "crypt", printed_name: "Alan", card_types: "Vampire")
      add_line(deck, 1, 100_900, card: library, count: 3, printed_name: "Abactor", card_types: "Action")
    end
  end

  test "LAY-06 the archive detail shows the header, then the crypt, the library and the comment" do
    full_deck_with_lines

    get twda_deck_path("full")

    blocks = css_select(".deck-detail > .deck-detail-header > div.card-detail-heading, .deck-detail > section > h2, .deck-detail > h2").map { _1["id"] || _1["class"] || _1.text }
    assert_equal [ "card-detail-heading", "twda-crypt", "twda-library", "Comentário do deck" ], blocks
  end

  test "LAY-24 the header gives the result, event and strategy, the pilot and totals, and five summary cards in order" do
    full_deck_with_lines

    get twda_deck_path("full")

    assert_equal [ "2 GW · 7.5 VP · final 3.0 VP · vencedor", "TWDA · Torneio Completo", "Sem estratégia definida" ], cells(".deck-detail-kicker .badge")
    assert_select ".card-detail-heading > h1", "Deck Completo"
    assert_select ".deck-detail-subtitle", "Pilotado por Ana · Cripta 2 · Biblioteca 3"
    assert_equal [ "Evento & Data", "Localização", "Formato & Modalidade", "Escala do Torneio", "Desempenho" ], cells(".deck-detail-card .card-title")
    assert_select ".deck-detail-cards.row-cols-1.row-cols-md-2.row-cols-xl-5"
    assert_select ".deck-detail-card a.btn[href=?][rel=?]", "https://example.test/evento", "noopener noreferrer", text: "Evento"
  end

  test "LAY-33 every value of the source stays in its card, absent ones are left out and the comment follows the lists" do
    full_deck_with_lines

    get twda_deck_path("full")

    cards = css_select(".deck-detail-card").map { |card| card.css("dt").map(&:text).zip(card.css("dd").map { _1.text.squish }) }
    assert_equal [
      [ [ "Evento", "Torneio Completo" ], [ "Data", "01/05/2022 – 02/05/2022" ], [ "Endereço do evento", "https://example.test/evento" ] ],
      [ [ "Local", "Lisboa" ], [ "País", "🇵🇹 Portugal" ] ],
      [ [ "Formato", "Standard" ], [ "Online", "Não" ], [ "Com final", "Sim" ] ],
      [ [ "Jogadores", "20" ], [ "Rodadas", "3" ] ],
      [ [ "Jogador", "Ana" ], [ "Autor", "Autor X" ], [ "Vitórias de jogo nas rodadas", "2" ], [ "Pontos de vitória nas rodadas", "7.5" ],
        [ "Pontos de vitória na final", "3.0" ], [ "Vencedor do torneio", "Sim" ] ]
    ], cards
    assert_operator response.body.index("linha um"), :>, response.body.index('id="twda-library"')

    make_deck("min", author: "", comment: "")
    get twda_deck_path("min")

    assert_equal [ "Evento & Data", "Desempenho" ], cells(".deck-detail-card .card-title")
    assert_select ".deck-detail-card a.btn", 0
  end

  test "LAY-09 card, archetype, clan, discipline and return links keep their destinations" do
    full_deck_with_lines

    get twda_deck_path("full")

    assert_select ".deck-detail-list a[href=?]", card_path(Card.find(100_900)), text: "Abactor"
    assert_select ".deck-detail-archetype a[href=?]", twda_decks_path(archetype: "Ventrue (dom for)")
    assert_select ".deck-detail-archetype a[href=?]", twda_decks_path(clan: "Ventrue")
    assert_select ".deck-detail-archetype a[href=?]", twda_decks_path(discipline: "dom")
    assert_select ".page-bar nav[aria-label=Trilha] a[href=?]", twda_decks_path, text: "Decks Vencedores"
    assert_select ".page-bar a.btn[href=?]", new_twda_deck_copy_path("full")
  end

  def corrected_deck
    reset_strategy_config!
    admin = users(:one)
    admin.grant_role!("admin")
    deck = make_deck("adm", auto_strategy: strategy("bleed"))
    add_line(deck, 0, 1, kind: "crypt")
    [ admin, deck ]
  end

  test "LAY-08 the admin keeps the strategy panel between the header and the crypt; other people get none of it" do
    admin, deck = corrected_deck
    Strategy::Correction.set!(deck, "vote", actor: admin)

    [ nil, users(:two) ].each do |viewer|
      sign_in_as viewer if viewer
      get twda_deck_path("adm")

      assert_response :success
      assert_select ".twda-strategy-admin, .twda-strategy-history, #twda-strategy-audits", 0
      assert_select "select[name=strategy]", 0
      assert_not_includes response.body, admin.username
    end

    sign_in_as admin
    get twda_deck_path("adm")

    blocks = css_select(".deck-detail > .deck-detail-header > div.card-detail-heading, .deck-detail > section").map { _1["class"] }
    assert_equal [ "card-detail-heading", "card twda-strategy-admin", "card deck-detail-section deck-detail-section--crypt" ], blocks
  end

  test "LAY-26 the panel keeps save, identify and remove, and the history starts closed" do
    admin, deck = corrected_deck
    sign_in_as admin
    get twda_deck_path("adm")

    assert_select ".twda-strategy-admin button", text: "Salvar correção"
    assert_select ".twda-strategy-admin button", text: "Identificar estratégia"
    assert_select ".twda-strategy-admin button", text: "Remover correção", count: 0

    Strategy::Correction.set!(deck, "vote", actor: admin)
    get twda_deck_path("adm")

    assert_select ".twda-strategy-admin button", text: "Remover correção"
    assert_select "details.twda-strategy-history:not([open]) > summary", "Histórico 1"
    assert_select "details.twda-strategy-history table tbody tr", 1
    assert_select ".twda-strategy-admin table", 1
  end

  test "LAY-24 each header badge takes its own colors, with no utility that overrides them" do
    admin, = corrected_deck
    sign_in_as admin
    get twda_deck_path("adm")

    %w[event strategy].each do |style|
      assert_select ".deck-detail-kicker .badge.deck-badge--#{style}", 1
      assert_select ".deck-detail-kicker .badge.deck-badge--#{style}.text-body", 0
      assert_select ".deck-detail-kicker .badge.deck-badge--#{style}.border-secondary", 0
    end
  end

  test "LAY-26 the history control is a closed native details whose summary carries a down arrow" do
    admin, = corrected_deck
    sign_in_as admin
    get twda_deck_path("adm")

    assert_select "details.twda-strategy-history:not([open]) > summary:not(.btn) > svg.icon-chevron-down[aria-hidden=true]", 1
  end

  def detailed_deck
    clan = Clan.find_or_create_by!(name: "Salubri")
    aus = Discipline.find_or_create_by!(abbrev: "aus") { _1.name = "Auspex" }
    dom = Discipline.find_or_create_by!(abbrev: "dom") { _1.name = "Dominate" }
    vampire = Card.create!(id: 200_800, kind: :crypt, name: "Abaddon", card_type: "Vampire", capacity: 8, crypt_group: "7")
    vampire.clans << clan
    vampire.card_disciplines.create!(discipline: aus, level: "superior")
    vampire.card_disciplines.create!(discipline: dom, level: "inferior")
    hybrid = Card.create!(id: 100_800, kind: :library, name: "Touch", card_type: "Action/Combat")
    master = Card.create!(id: 100_801, kind: :library, name: "Vessel", card_type: "Master")
    %w[Action Combat].each { hybrid.card_types << CardType.find_or_create_by!(name: _1) }
    master.card_types << CardType.find_or_create_by!(name: "Master")

    make_deck("det").tap do |deck|
      add_line(deck, 0, 200_800, card: vampire, count: 2, kind: "crypt", printed_name: "Abaddon", card_types: "Vampire")
      add_line(deck, 1, 100_800, card: hybrid, count: 2, printed_name: "Touch", card_types: "Action/Combat", comment: "boa", suffix: "(Adv)")
      add_line(deck, 2, 100_801, card: master, count: 1, printed_name: "Vessel", card_types: "Master")
      add_line(deck, 3, 999_999, count: 1, printed_name: "Ghost", card_types: "Reaction", comment: "sumiu")
    end
  end

  def lines(kind) = cells(".deck-detail-section--#{kind} .deck-detail-list li")

  test "LAY-07 every persisted type of a line is shown, double types included" do
    detailed_deck

    get twda_deck_path("det")

    hybrid = css_select(".deck-detail-section--library .deck-detail-list li").find { _1.text.include?("Touch") }
    assert_equal %w[Action Combat], hybrid.css(".deck-detail-type").map { _1.text.strip }
  end

  test "LAY-126 the TWDA library uses the shared group and line markup, with no owner controls" do
    detailed_deck

    get twda_deck_path("det")

    assert_select "section.deck-detail-section--library > .deck-detail-boxes > .deck-detail-box > h3.deck-detail-group + ul.deck-detail-list > li.deck-line", minimum: 1
    assert_select "section.deck-detail-section--library li.deck-line--owner", 0
  end

  test "LAY-129 the TWDA pills, bar and groups follow the fixed order of the precon" do
    detailed_deck

    get twda_deck_path("det")

    assert_equal [ "Todos 4", "Master 1 25%", "Action 2 50%", "Combat 2 50%", "Reaction 1 25%" ], cells(".deck-detail-section--library .deck-detail-choices label")
    assert_equal [ "Master [1] 25% da biblioteca", "Action [2] 50% da biblioteca", "Reaction [1] 25% da biblioteca" ], cells(".deck-detail-group")
  end

  test "LAY-130 a single type with an icon is only the icon for a screen reader, two types keep their badges and the crypt line keeps its type" do
    detailed_deck

    get twda_deck_path("det")

    vessel = css_select(".deck-detail-section--library .deck-line").find { _1.text.include?("Vessel") }
    assert_select vessel, ".deck-line-icon svg", 1
    assert_select vessel, ".deck-detail-type.visually-hidden", text: "Master"
    ghost = css_select(".deck-detail-section--library .deck-line").find { _1.text.include?("Ghost") }
    assert_select ghost, ".deck-detail-type.visually-hidden", text: "Reaction"
    assert_includes ghost.text, "não resolvida"
    assert_includes ghost.text, "sumiu"
    touch = css_select(".deck-detail-section--library .deck-line").find { _1.text.include?("Touch") }
    assert_select touch, ".deck-detail-type:not(.visually-hidden)", 2
    assert_select ".deck-detail-section--crypt .deck-line .deck-detail-type", text: "Vampire"
  end

  test "LAY-25 a crypt line carries capacity, group, clan and disciplines, and the library boxes count each card once" do
    detailed_deck

    get twda_deck_path("det")

    assert_equal [ "2x Abaddon Cap. 8 G7 Salubri Vampire" ], lines("crypt")
    assert_select ".deck-detail-attributes svg[role=img][aria-label=?][data-krcg=?]", "Auspex superior", "disc/sup/aus"
    assert_select ".deck-detail-attributes svg[role=img][aria-label=?][data-krcg=?]", "Dominate inferior", "disc/inf/dom"
    assert_equal [ "Master [1] 25% da biblioteca", "Action [2] 50% da biblioteca", "Reaction [1] 25% da biblioteca" ], cells(".deck-detail-group")
    assert_equal [ "1x Vessel Master", "2x Touch (Adv) Action Combat — boa", "1x Ghost não resolvida Reaction — sumiu" ], lines("library")
    assert_no_match(/\b(Jyhad|KoT|V5)\b/, css_select(".deck-detail-list").map(&:text).join)
  end

  test "LAY-25 the two modes are chosen by the address and nothing is remembered" do
    detailed_deck

    get twda_deck_path("det", view: "banner")

    assert_select ".deck-detail.deck-detail--banner"
    assert_select "input[name=view][value=banner][checked]"
    assert_equal [ "Agrupada por Tipo", "Lista Única Original", "Faixas Ilustradas (VTES)" ], cells("label[for^=deck-view-]")

    get twda_deck_path("det")

    assert_select ".deck-detail.deck-detail--grouped"
    assert_select "input[name=view][value=grouped][checked]"
  end

  test "LAY-131 and LAY-132 the three modes of the TWDA deck, the old tactical one and unknown values falling to the default, with search, type, totals and preview kept" do
    detailed_deck

    get twda_deck_path("det", view: "flat", q: "Touch", type: "Action")
    assert_select ".deck-detail.deck-detail--flat"
    assert_select "input[name=view][value=flat][checked]"
    assert_select ".deck-detail-boxes", 0
    assert_select "input#deck-filter-q[value=Touch]"
    assert_select "input[name=type][value=Action][checked]"
    assert_select ".deck-detail-section--library li.deck-line", 1
    assert_select ".deck-detail-section--library button.deck-card-preview-toggle", minimum: 1

    get twda_deck_path("det", view: "banner")
    assert_select ".deck-detail.deck-detail--banner .deck-detail-boxes .deck-detail-box", minimum: 1
    assert_select ".deck-detail-section--crypt li.deck-line", 1
    assert_select ".deck-detail-section--library button.deck-card-preview-toggle", minimum: 1

    [ "tactical", "nope", "" ].each do |value|
      get twda_deck_path("det", view: value)
      assert_select ".deck-detail.deck-detail--grouped"
      assert_select "input[name=view][value=grouped][checked]"
      assert_select ".deck-detail-boxes", minimum: 1
    end
  end

  test "LAY-35 an unresolved line keeps quantity, source name, type and comment, with no card link" do
    detailed_deck

    get twda_deck_path("det", q: "ghost")

    assert_equal [ "1x Ghost não resolvida Reaction — sumiu" ], lines("library")
    assert_select ".deck-detail-list a", 0
  end

  test "LAY-43 both sections carry the precon's summaries, counting unresolved lines in totals and types only" do
    detailed_deck

    get twda_deck_path("det")

    assert_equal [ "Total", "Capacidade Média", "Disciplinas Base" ], cells(".deck-detail-section--crypt dt")
    assert_select ".deck-detail-section--crypt .deck-detail-description", "1 vampiro único · Grupos G7 · Salubri"
    assert_equal [ "Composição", "Foco Principal", "Suporte & Economia" ], cells(".deck-detail-section--library dt")
    assert_select ".deck-detail-section--library .deck-detail-description", "4 cópias totais · 3 cartas distintas · 4 categorias"
    assert_equal [ "Todos 4", "Master 1 25%", "Action 2 50%", "Combat 2 50%", "Reaction 1 25%" ], cells(".deck-detail-distribution label")

    get twda_deck_path("det", type: "Combat")

    assert_equal [ "Combat [2] 50% da biblioteca" ], cells(".deck-detail-group")
    assert_equal [ "2x Abaddon Cap. 8 G7 Salubri Vampire" ], lines("crypt")
  end

  test "LAY-89 the preview of a TWDA line stays open from the link to the panel" do
    deck = make_deck("l89")
    add_line(deck, 0, 100_089, card: Card.create!(id: 100_089, kind: :library, name: "Abactor", card_type: "Action"), count: 1, printed_name: "Abactor")

    get twda_deck_path("l89")

    assert_select ".deck-detail-list a[data-action='mouseenter->card-preview#show focus->card-preview#show mouseleave->card-preview#hide blur->card-preview#hide']", minimum: 1
    assert_select "#card-preview[data-card-preview-target=panel][data-action='mouseenter->card-preview#keep focusin->card-preview#keep mouseleave->card-preview#hide focusout->card-preview#hide']", 1
  end

  test "LAY-99 and LAY-100 the TWDA detail has the filled magnifier inside the field and the preview button after the link" do
    deck = make_deck("l99")
    add_line(deck, 0, 100_099, card: Card.create!(id: 100_099, kind: :library, name: "Abactor", card_type: "Action"), count: 1, printed_name: "Abactor")

    get twda_deck_path("l99")

    assert_select ".deck-detail-search button.btn.btn-secondary.deck-detail-search-button[type=submit][aria-label] + input[type=search][name=q]", 1
    assert_select ".deck-detail-list li .deck-line-name > a + button.deck-card-preview-toggle", 1
  end

  test "LAY-103 and LAY-104 a TWDA line keeps the Nx count first and no owner arrangement or stepper" do
    deck = make_deck("l103")
    add_line(deck, 0, 100_103, card: Card.create!(id: 100_103, kind: :library, name: "Abactor", card_type: "Action"), count: 1, printed_name: "Abactor")

    get twda_deck_path("l103")

    assert_select "li.deck-line--owner, .deck-line-stepper, .deck-line-controls", 0
    css_select(".deck-detail-list li.deck-line").each { assert_equal "deck-line-count", _1.element_children.first["class"].split.first }
  end

  test "LAY-85 a line of a TWDA deck opens on the image, with the text hidden and the flip button" do
    deck = make_deck("l85")
    add_line(deck, 0, 100_085, card: Card.create!(id: 100_085, kind: :library, name: "Abactor", card_type: "Action"), count: 1, printed_name: "Abactor")

    get twda_deck_path("l85")

    template = Nokogiri::HTML.fragment(css_select("template[id^=card-preview-template-]").find { _1.inner_html.include?("<img") }.inner_html)
    assert_equal 1, template.css("[data-card-preview-target=image] img[src^='/card-images/']").size
    assert_not_nil template.at_css("[data-card-preview-target=text][hidden]")
    button = template.at_css("button[data-action='card-preview#flip']")
    assert_equal [ "Mostrar texto da carta", "Mostrar texto da carta", "false" ], [ button["aria-label"], button["title"], button["aria-pressed"] ]
    assert_not_nil button.at_css("svg.icon-arrow-repeat")
  end
end
