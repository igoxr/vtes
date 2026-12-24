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

  def with_card_images(*files)
    previous = Rails.configuration.x.card_images_dir
    Dir.mktmpdir do |dir|
      files.each { File.binwrite(File.join(dir, _1), "x") }
      Rails.configuration.x.card_images_dir = dir
      yield
    end
  ensure
    Rails.configuration.x.card_images_dir = previous
  end

  def preview_line(card) = Line.new(count: 2, name: card.name, href: "/cards/#{card.id}", types: [ "Vampire" ], preview: card)

  test "LAY-39 a resolved line carries a preview template with the attributes and the local image" do
    card = Card.create!(id: 920_001, kind: :crypt, name: "Amelia", card_type: "Vampire", capacity: 7, crypt_group: "2")
    card.clans << Clan.find_or_create_by!(name: "Brujah antitribu")
    card.card_disciplines.create!(discipline: Discipline.find_or_create_by!(abbrev: "pot") { _1.name = "Potence" }, level: "superior")

    with_card_images("ameliag2.jpg") do
      render_inline Components::DeckDetailComponent.new(title: "Deck", sections: [ Section.new(id: "x-crypt", title: "Cripta", lines: [ preview_line(card) ]) ])
    end

    template = Nokogiri::HTML4.fragment(rendered_content).at_css("template")
    text = template.at_css("[data-card-preview-target=text]")
    assert_equal [ "Vampire", "Amelia" ], text.css("p").map { _1.text.strip }
    assert_equal [ "Capacidade", "Clã", "Grupo", "Disciplinas" ], text.css("dt").map(&:text)
    assert_equal [ "7", "#{CardsHelper::CLAN_ICONS["Brujah antitribu"]}Brujah antitribu", "G2", "" ], text.css("dd").map(&:text)
    assert_not_nil text.at_css("dd .deck-chip svg[data-krcg='disc/sup/pot']")
    assert_equal [ "Cópias no deck" ], template.css(".deck-card-preview-footer dt").map(&:text)
    assert_equal [ "2" ], template.css(".deck-card-preview-footer dd").map(&:text)
    assert_equal [ [ "/card-images/ameliag2.jpg", "Amelia" ] ], template.css("[data-card-preview-target=image] img").map { [ _1["src"], _1["alt"] ] }
    assert_equal [ "Mostrar texto da carta" ], template.css("button[data-action='card-preview#flip'][aria-pressed=false]").map { _1["aria-label"] }
    assert_selector "button[type=button][aria-label='Prévia de Amelia'][aria-expanded=false][aria-controls=card-preview] > svg.icon-eye:first-child"
    assert_selector "#card-preview[hidden]", visible: :all
    assert_selector "#card-preview button[type=button][aria-label='Fechar prévia'][data-action='card-preview#close'] > svg.icon-x-lg:first-child", visible: :all
    assert_selector "#card-preview [data-card-preview-target=content]", visible: :all
    assert_selector "a[href='/cards/920001'][data-card-preview-template-param=#{template['id']}]"
    assert_no_selector "li img"
    assert_no_selector "[src*='krcg.org'], [href*='krcg.org']", visible: :all
  end

  test "LAY-39 a card without a local file has a preview with no image" do
    card = Card.create!(id: 920_002, kind: :library, name: "Abbot", card_type: "Master")

    with_card_images do
      render_inline Components::DeckDetailComponent.new(title: "Deck", sections: [ Section.new(id: "x-library", title: "Biblioteca", lines: [ preview_line(card) ]) ])
    end

    assert_includes rendered_content, "Cópias no deck"
    assert_not_includes rendered_content, "<img"
  end
end
