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
    assert_equal [ "Saulot Rush", "Event a1", "01/05/2022", "Dante", "Salubri (for)" ], cells("tbody tr td")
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

    assert_equal "Sem clã", cells("tbody td:last-child").first
    assert_equal [ "Deck", "Evento", "Data", "Jogador", "Arquétipo" ], cells("thead th")
    assert_equal [ "1 deck encontrado (Página 1 de 1)" ], cells("p").grep(/encontrado/)
    assert_select "nav a", text: "Decks vencedores"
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
  end

  test "the number of queries does not grow with the number of decks" do
    3.times { |i| make_deck("q#{i}", clan: "Ventrue", label: "Ventrue (dom)", tags: %w[dom]) }
    get twda_decks_path
    few = query_count { get twda_decks_path }

    20.times { |i| make_deck("w#{i}", clan: "Ventrue", label: "Ventrue (dom)", tags: %w[dom]) }
    many = query_count { get twda_decks_path }

    assert_equal few, many
  end
end
