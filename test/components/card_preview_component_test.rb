require "test_helper"

class Components::CardPreviewComponentTest < ViewComponent::TestCase
  Entry = Components::CardPreviewComponent::Entry

  def card = Card.new(id: 920_201, kind: :library, name: "Aid from Bats", card_type: "Combat")

  test "LAY-58 renders the closed panel with its close button and one template per entry" do
    render_inline Components::CardPreviewComponent.new(entries: [ Entry.new(id: "t-0", card:, types: [ "Combat" ], footer_label: "Cópias no deck", footer_value: 3) ])

    assert_selector "#card-preview[hidden][data-card-preview-target=panel]", visible: :all
    assert_selector "#card-preview button[aria-label='Fechar prévia'][data-action='card-preview#close']", visible: :all
    template = Nokogiri::HTML4.fragment(rendered_content).at_css("template#t-0")
    assert_equal [ "Combat", "Aid from Bats" ], template.css("p").map { _1.text.strip }
    assert_equal [ "Cópias no deck" ], template.css("dt").map(&:text)
    assert_equal [ "3" ], template.css("dd").map(&:text)
  end

  test "LAY-74 the footer and the panel id are the caller's, as in the suggestions list" do
    render_inline Components::CardPreviewComponent.new(id: "suggestion-preview",
      entries: [ Entry.new(id: "suggestion-preview-template-0", card:, types: [ "Combat" ], footer_label: "Presença TWDA", footer_value: "em 40% dos TWDA") ])

    assert_selector "#suggestion-preview[hidden]", visible: :all
    template = Nokogiri::HTML4.fragment(rendered_content).at_css("template#suggestion-preview-template-0")
    assert_equal [ "Presença TWDA" ], template.css("dt").map(&:text)
    assert_equal [ "em 40% dos TWDA" ], template.css("dd").map(&:text)
  end

  test "LAY-58 nothing is drawn without entries" do
    render_inline Components::CardPreviewComponent.new(entries: [])

    assert_empty rendered_content.strip
  end

  test "LAY-89 the panel keeps the preview open on pointer and focus and schedules the closing when both leave" do
    render_inline Components::CardPreviewComponent.new(entries: [ Entry.new(id: "t-0", card:, types: [ "Combat" ], footer_label: "Cópias no deck", footer_value: 3) ])

    assert_selector "#card-preview[data-action='mouseenter->card-preview#keep focusin->card-preview#keep mouseleave->card-preview#hide focusout->card-preview#hide']", visible: :all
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

  def crypt_card(id: 920_210, group: "2", capacity: 7, text: "Camarilla Prince: +1 bleed.\nLine two <b>x</b>", clan: "Brujah antitribu", discipline: true)
    Card.create!(id:, kind: :crypt, name: "Amelia", card_type: "Vampire", capacity:, crypt_group: group, text:).tap do |card|
      card.clans << Clan.find_or_create_by!(name: clan) if clan
      card.card_disciplines.create!(discipline: Discipline.find_or_create_by!(abbrev: "pot") { _1.name = "Potence" }, level: "superior") if discipline
    end
  end

  def library_card(id: 920_211)
    Card.create!(id:, kind: :library, name: "Abbot", card_type: "Master", text: "Locked.\nSecond.").tap do |card|
      card.card_discipline_requirements.create!(discipline: Discipline.find_or_create_by!(abbrev: "aus") { _1.name = "Auspex" }, group: 0)
    end
  end

  def entry(card, id: "t-0") = Entry.new(id:, card:, types: [ card.card_type ], footer_label: "Cópias no deck", footer_value: 3)

  def template(id = "t-0") = Nokogiri::HTML4.fragment(rendered_content).at_css("template##{id}")

  test "LAY-85 a card with a local image opens on the image with the footer and a button of the icon, label and aria-pressed false" do
    with_card_images("ameliag2.jpg") { render_inline Components::CardPreviewComponent.new(entries: [ entry(crypt_card) ]) }

    template = template()
    assert_equal [ [ "/card-images/ameliag2.jpg", "Amelia" ] ], template.css("[data-card-preview-target=image] img").map { [ _1["src"], _1["alt"] ] }
    assert_nil template.at_css("[data-card-preview-target=image]")["hidden"]
    assert_not_nil template.at_css("[data-card-preview-target=text][hidden]")
    assert_equal [ "Cópias no deck" ], template.css(".deck-card-preview-footer dt").map(&:text)
    button = template.at_css("button[data-action='card-preview#flip']")
    assert_equal [ "Mostrar texto da carta", "Mostrar texto da carta", "false" ], [ button["aria-label"], button["title"], button["aria-pressed"] ]
    assert_not_nil button.at_css("svg.icon-arrow-repeat")
    assert_equal "", button.text.strip
  end

  test "LAY-86 the text of a crypt card tells its type, name, clans with icons, group as G, capacity, disciplines with icons and text" do
    with_card_images("ameliag2.jpg") { render_inline Components::CardPreviewComponent.new(entries: [ entry(crypt_card) ]) }

    text = template.at_css("[data-card-preview-target=text]")
    assert_equal [ "Vampire", "Amelia" ], text.css("p").first(2).map { _1.text.strip }
    assert_equal [ "Capacidade", "Clã", "Grupo", "Disciplinas" ], text.css("dt").map(&:text)
    dd = text.css("dd")
    assert_equal "7", dd[0].text
    assert_equal "#{CardsHelper::CLAN_ICONS["Brujah antitribu"]}Brujah antitribu", dd[1].text
    assert_not_nil dd[1].at_css("span.icon--clan[aria-hidden=true]")
    assert_equal "G2", dd[2].text
    assert_not_nil dd[3].at_css(".deck-chip svg[data-krcg='disc/sup/pot']")
    card_text = text.at_css(".deck-card-preview-card-text")
    assert_equal 1, card_text.css("br").size
    assert_equal "Camarilla Prince:", card_text.at_css("strong").text
    assert_equal "Line two <b>x</b>", card_text.children.last.text
    assert_nil card_text.at_css("b")
  end

  test "LAY-86 a library card lists the disciplines it asks for with icons and no capacity, clan or group" do
    with_card_images("abbot.jpg") { render_inline Components::CardPreviewComponent.new(entries: [ entry(library_card) ]) }

    text = template.at_css("[data-card-preview-target=text]")
    assert_equal [ "Disciplinas" ], text.css("dt").map(&:text)
    assert_not_nil text.at_css("dd svg[data-krcg='disc/inf/aus']")
    assert_equal "Auspex", text.at_css("dd").text.strip
    assert_equal 1, text.css(".deck-card-preview-card-text br").size
  end

  test "LAY-86 a field the card lacks is left out, and the group ANY stays ANY" do
    card = crypt_card(id: 920_212, group: "ANY", capacity: nil, text: "", clan: nil, discipline: false)
    with_card_images("ameliaadv.jpg") { render_inline Components::CardPreviewComponent.new(entries: [ entry(card) ]) }

    text = template.at_css("[data-card-preview-target=text]")
    assert_equal [ "Grupo" ], text.css("dt").map(&:text)
    assert_equal [ "ANY" ], text.css("dd").map(&:text)
    assert_nil text.at_css(".deck-card-preview-card-text")
  end

  test "LAY-86 the preview has no link and a single button in its template" do
    with_card_images("ameliag2.jpg") { render_inline Components::CardPreviewComponent.new(entries: [ entry(crypt_card) ]) }

    assert_empty template.css("a")
    assert_equal 1, template.css("button").size
  end

  test "LAY-87 every template is born on the image and the controller keeps the mode nowhere" do
    with_card_images("ameliag2.jpg", "abbot.jpg") do
      render_inline Components::CardPreviewComponent.new(entries: [ entry(crypt_card), entry(library_card, id: "t-1") ])
    end

    %w[t-0 t-1].each do |id|
      assert_nil template(id).at_css("[data-card-preview-target=image]")["hidden"]
      assert_not_nil template(id).at_css("[data-card-preview-target=text][hidden]")
      assert_equal "false", template(id).at_css("button")["aria-pressed"]
    end
    source = Rails.root.join("app/javascript/controllers/card_preview_controller.js").read
    %w[localStorage sessionStorage cookie].each { assert_not_includes source, _1 }
  end

  test "LAY-88 a card without a local file opens on the text alone, with no image and no button" do
    with_card_images { render_inline Components::CardPreviewComponent.new(entries: [ entry(crypt_card) ]) }

    template = template()
    assert_nil template.at_css("[data-card-preview-target=text]")["hidden"]
    assert_nil template.at_css("img")
    assert_nil template.at_css("[data-card-preview-target=image]")
    assert_nil template.at_css("button")
    assert_equal [ "Cópias no deck" ], template.css(".deck-card-preview-footer dt").map(&:text)
  end
end
