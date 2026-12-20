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
    assert_select "h2#precon-crypt", "Cripta (1 carta)"
    assert_select "h2#precon-library", "Biblioteca (2 cartas)"
    crypt, library = %w[crypt library].map { |kind| css_select("h2#precon-#{kind} + ul.deck-detail-list li").map { _1.text.squish } }
    assert_equal [ "1x Nameless Wanderer Vampire" ], crypt
    assert_equal [ "2x Abbot Action Modifier Reaction" ], library
    assert_select "a[href='#{card_path(Card.find(100002))}']", "Abbot"
  end

  test "a product with only one kind of card omits the other section (LRF-09)" do
    get precon_path("kot-b")

    assert_select "h2#precon-crypt", "Cripta (2 cartas)"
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
    { heading: css_select(".deck-detail > .card-detail-heading > h1").size,
      badges: css_select(".deck-detail .card-detail-badges > .badge .deck-detail-badge-label").map(&:text),
      summary: css_select(".deck-detail > dl.deck-detail-summary > .card-attribute > dt").any?,
      lists: css_select(".deck-detail > h2 + ul.deck-detail-list").size }
  end

  test "TWDA and precon details render through the same deck detail component (LRF-14)" do
    deck = twda_deck

    get precon_path("httb-psal")
    precon = detail_structure
    get twda_deck_path(deck)
    twda = detail_structure

    assert_equal [ 1, 2 ], [ precon[:heading], precon[:lists] ]
    assert_equal [ 1, 2 ], [ twda[:heading], twda[:lists] ]
    assert precon[:summary] && twda[:summary]
    assert_equal [ "Expansão", "Código", "Cripta", "Biblioteca" ], precon[:badges]
    assert_equal [ "Evento", "Jogador", "Resultado", "Cripta", "Biblioteca" ], twda[:badges]
    assert_select ".deck-detail h2 + ul.deck-detail-list li", text: "2x Nameless Wanderer Vampire"
  end

  test "a precon header shows Expansão, Código and the crypt and library totals; date, back and card links stay (LRF-15)" do
    get precon_path("httb-psal")

    assert_equal [ "Expansão Heirs to the Blood", "Código PSal", "Cripta 1", "Biblioteca 2" ], css_select(".card-detail-badges > .badge").map { _1.text.squish }
    assert_select ".deck-detail-summary dt", "Lançamento"
    assert_select ".page-bar nav[aria-label=Trilha] a[href=?]", precons_path, text: "Precons"
    assert_select ".deck-detail-list a[href=?]", card_path(Card.find(100002)), text: "Abbot"
    assert_select ".deck-detail-list a[href=?]", card_path(Card.find(200006)), text: "Nameless Wanderer"
  end

  test "a TWDA header shows Evento, Jogador, Resultado and totals; the summary, links and copy stay (LRF-16)" do
    deck = twda_deck

    get twda_deck_path(deck)

    assert_equal [ "Evento Torneio LRF", "Jogador Ana", "Resultado 2 GW · 7.5 VP · final 3.0 VP · vencedor", "Cripta 2", "Biblioteca 3" ],
                 css_select(".card-detail-badges > .badge").map { _1.text.squish }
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
    assert_equal [ "2x Nameless Wanderer Vampire", "3x Ghost Card não resolvida Action Modifier Reaction — boa" ], lines
    assert_equal [ "Vampire", "Action Modifier", "Reaction" ], css_select(".deck-detail-list .badge").map { _1.text.strip }
    assert_select ".deck-detail-list a", 1
    assert_no_match(/Hecata|Independent|Camarilla/, css_select(".deck-detail-list").map(&:text).join)
  end

  test "a field the source did not give leaves no badge and no value (LRF-18)" do
    deck = twda_deck("bare", score: false, player: nil)

    get twda_deck_path(deck)

    labels = css_select(".card-detail-badges > .badge .deck-detail-badge-label").map(&:text)
    assert_equal [ "Evento", "Cripta", "Biblioteca" ], labels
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
end
