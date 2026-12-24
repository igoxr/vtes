module Components
  class DeckSectionComponentPreview < ViewComponent::Preview
    layout false

    def crypt
      line = DeckSectionComponent::Line
      summary = DeckSectionComponent::SummaryCard.new(title: "Total", value: "1 carta", detail: "1 única · 100%")
      render DeckSectionComponent.new(section: DeckSectionComponent::Section.new(
        id: "deck-crypt", kind: "crypt", count: 1, title: "Cripta [1]", description: "1 vampiro único", summary: [ summary ],
        lines: [ line.new(count: 1, name: "Aaradhya", href: "#", types: [ "Vampire" ]) ]))
    end

    def library_grouped
      line = DeckSectionComponent::Line.new(count: 4, name: "Aid from Bats", href: "#", types: [ "Combat" ],
                                            actions: '<span class="deck-line-count">4x</span>'.html_safe)
      render DeckSectionComponent.new(section: DeckSectionComponent::Section.new(
        id: "deck-library", kind: "library", count: 4, title: "Biblioteca [4]", lines: [ line ],
        distribution: DeckSectionComponent::Distribution.new(rows: [ [ "Combat", 4, 100.0 ] ], total: 4, selected: nil),
        groups: [ DeckSectionComponent::Group.new(title: "Combat", copies: 4, share: 100.0, lines: [ line ]) ]))
    end
  end
end
