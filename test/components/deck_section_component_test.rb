require "test_helper"

class Components::DeckSectionComponentTest < ViewComponent::TestCase
  Line = Components::DeckSectionComponent::Line
  Section = Components::DeckSectionComponent::Section

  def card(id, name) = Card.new(id:, kind: :library, name:, card_type: "Combat")

  def section(lines, **) = Section.new(id: "deck-library", kind: "library", count: lines.sum(&:count), title: "Biblioteca [#{lines.sum(&:count)}]", lines:, **)

  test "LAY-58 draws the heading, the lines and the preview button of a section, the panel being the caller's" do
    bats = card(920_301, "Aid from Bats")
    render_inline Components::DeckSectionComponent.new(section: section([ Line.new(count: 2, name: "Aid from Bats", href: "/cards/1", types: [ "Combat" ], preview: bats) ]),
                                                       preview_panel: "my-panel")

    assert_selector "section[aria-labelledby=deck-library] h2#deck-library .deck-bracket", text: "[2]"
    assert_selector "li.deck-line .deck-line-count", text: "2x"
    assert_selector "button[aria-expanded=false][aria-controls=my-panel][aria-label='Prévia de Aid from Bats']"
    assert_no_selector "template", visible: :all
  end

  test "LAY-58 the previews follow the order the lines are drawn and name their templates by section and position" do
    first, second = card(920_302, "Alpha"), card(920_303, "Beta")
    lines = [ Line.new(count: 1, name: "Alpha", href: "#", preview: first), Line.new(count: 3, name: "Gamma", href: "#"), Line.new(count: 2, name: "Beta", href: "#", preview: second) ]
    component = Components::DeckSectionComponent.new(section: section(lines))

    entries = component.previews
    render_inline component

    assert_equal [ "card-preview-template-deck-library-0", "card-preview-template-deck-library-1" ], entries.map(&:id)
    assert_equal [ first, second ], entries.map(&:card)
    assert_equal [ 1, 2 ], entries.map(&:footer_value)
    assert_equal entries.map(&:id), page.all("button[data-card-preview-template-param]").map { _1["data-card-preview-template-param"] }
  end

  test "LAY-130 a single type without an icon stays as text, and one with an icon is only for a screen reader" do
    render_inline Components::DeckSectionComponent.new(section: section([
      Line.new(count: 1, name: "Odd", types: [ "Zzz Unknown" ], quiet_types: true),
      Line.new(count: 1, name: "Doll", types: [ "Master" ], quiet_types: true) ]))

    assert_no_selector ".deck-line:first-child .deck-detail-type.visually-hidden"
    assert_selector ".deck-line:first-child .deck-detail-type", text: "Zzz Unknown"
    assert_selector ".deck-line:last-child .deck-detail-type.visually-hidden", text: "Master", visible: :all
  end

  test "LAY-62 a line with actions shows them in place of the count and keeps the card link and the advanced note" do
    actions = '<div class="deck-line-controls">controls</div>'.html_safe
    render_inline Components::DeckSectionComponent.new(section: section([ Line.new(count: 2, name: "Alan", href: "/cards/2", note: "(Avançada)", actions:) ]))

    assert_selector "li.deck-line .deck-line-controls", text: "controls"
    assert_no_selector "li.deck-line .deck-line-count"
    assert_selector "li.deck-line a[href='/cards/2']", text: "Alan"
    assert_selector "li.deck-line em", text: "(Avançada)"
  end

  test "LAY-103 the actions come after the name and the line wears the owner modifier, while a line without them keeps the count first" do
    owned = Line.new(count: 2, name: "Alan", href: "/cards/2", actions: '<div class="deck-line-controls">controls</div>'.html_safe)
    render_inline Components::DeckSectionComponent.new(section: section([ owned, Line.new(count: 3, name: "Beta", href: "/cards/3") ]))

    assert_equal %w[deck-line-name deck-line-controls], page.find("li.deck-line--owner").all("> *").map { _1[:class] }
    assert_selector "li.deck-line:not(.deck-line--owner) > .deck-line-count:first-child", text: "3x"
  end

  test "LAY-113 the type badges of a line share one box, and a line without types has none" do
    typed = Line.new(count: 2, name: "Shadow Boxing", href: "#", types: [ "Action Modifier", "Combat" ], actions: '<div class="deck-line-controls">controls</div>'.html_safe)
    render_inline Components::DeckSectionComponent.new(section: section([ typed, Line.new(count: 1, name: "Bare", href: "#") ]))

    assert_selector "li.deck-line--owner > .deck-line-types > .deck-detail-type", count: 2
    assert_equal %w[deck-line-icon deck-line-name deck-line-types deck-line-controls], page.find("li.deck-line--owner").all("> *").map { _1[:class].split.first }
    assert_selector ".deck-line-types", count: 1
  end

  test "LAY-62 the groups put each line in the box of its type with the count and the share" do
    line = Line.new(count: 4, name: "Aid from Bats", href: "#", types: [ "Combat" ])
    group = Components::DeckSectionComponent::Group.new(title: "Combat", copies: 4, share: 100.0, lines: [ line ])
    render_inline Components::DeckSectionComponent.new(section: section([ line ], groups: [ group ]))

    assert_selector ".deck-detail-box h3.deck-detail-group", text: "Combat [4] 100% da biblioteca", normalize_ws: true
    assert_selector ".deck-detail-box li.deck-line", count: 1
  end

  test "LAY-66 the type pills are radios of the page's deck-filter form and the selected one is checked" do
    line = Line.new(count: 4, name: "Aid from Bats", href: "#", types: [ "Combat" ])
    distribution = Components::DeckSectionComponent::Distribution.new(rows: [ [ "Combat", 4, 100.0 ] ], total: 4, selected: "Combat")
    render_inline Components::DeckSectionComponent.new(section: section([ line ], distribution:))

    assert_selector "input[type=radio][form=deck-filter][name=type]", count: 2
    assert_selector "input#deck-type-combat[checked][value=Combat]"
    assert_no_selector "input#deck-type-all[checked]"
  end

  test "LAY-62 an empty section with no cards says so and one the filter emptied says none was found" do
    render_inline Components::DeckSectionComponent.new(section: Section.new(id: "deck-crypt", kind: "crypt", count: 0, title: "Cripta [0]", lines: []))
    assert_selector "p.deck-detail-empty", text: "Nenhuma carta nesta seção."

    render_inline Components::DeckSectionComponent.new(section: Section.new(id: "deck-crypt", kind: "crypt", count: 3, title: "Cripta [3]", lines: []))
    assert_selector "p.deck-detail-empty", text: "Nenhuma carta encontrada."
  end

  test "LAY-89 the card link opens the preview on pointer and focus and schedules its closing when they leave" do
    render_inline Components::DeckSectionComponent.new(section: section([ Line.new(count: 2, name: "Aid from Bats", href: "/cards/1", types: [ "Combat" ], preview: card(920_304, "Aid from Bats")) ]))

    assert_selector "a[data-action='mouseenter->card-preview#show focus->card-preview#show mouseleave->card-preview#hide blur->card-preview#hide'][data-card-preview-template-param]"
  end
end
