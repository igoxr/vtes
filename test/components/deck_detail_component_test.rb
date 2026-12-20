require "test_helper"

class Components::DeckDetailComponentTest < ViewComponent::TestCase
  Line = Components::DeckDetailComponent::Line
  Section = Components::DeckDetailComponent::Section

  test "renders title, badges, summary and the lists in the TWDA format (LRF-14)" do
    render_inline Components::DeckDetailComponent.new(
      title: "Deck", badges: [ [ "Evento", "Torneio" ], [ "Jogador", nil ], [ "Cripta", 3 ] ], summary_cards: [ Components::DeckDetailComponent::InfoCard.new(title: "Evento & Data", rows: [ [ "Data", "01/05/2022" ], [ "Local", "" ] ]) ],
      sections: [ Section.new(id: "x-crypt", title: "Cripta (3 cartas)", lines: [ Line.new(count: 3, name: "Alan", href: "/cards/1", types: [ "Vampire" ], comment: "ok") ]),
                  Section.new(id: "x-library", title: "Biblioteca", lines: []) ])

    assert_selector "h1", text: "Deck"
    assert_equal [ "Evento Torneio", "Cripta 3" ], page.all(".card-detail-badges > .badge").map { _1.text.squish }
    assert_equal [ "Data" ], page.all(".deck-detail-summary dt").map(&:text)
    assert_selector "h2#x-crypt", text: "Cripta (3 cartas)"
    assert_no_selector "h2#x-library"
    assert_selector "ul.deck-detail-list li", text: "3x Alan Vampire — ok", normalize_ws: true
    assert_selector "li a[href='/cards/1']", text: "Alan"
    assert_selector "li .badge.deck-detail-type", text: "Vampire"
  end

  test "LAY-38 each line type badge carries its KRCG svg, on one line per card" do
    render_inline Components::DeckDetailComponent.new(title: "Deck", sections: [
      Section.new(id: "x-library", title: "Biblioteca", lines: [ Line.new(count: 2, name: "Alan", types: [ "Action", "Combat", "Imbued" ]) ]) ])

    assert_selector "ul.deck-detail-list li", count: 1
    assert_equal %w[Action Combat Imbued], page.all(".deck-detail-type").map { _1.text.strip }
    assert_equal %w[icon/action icon/combat], page.all(".deck-detail-type svg[aria-hidden=true]").map { _1["data-krcg"] }
  end
end
