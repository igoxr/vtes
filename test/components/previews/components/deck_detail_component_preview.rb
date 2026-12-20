module Components
  class DeckDetailComponentPreview < ViewComponent::Preview
    layout false

    def precon
      line = DeckDetailComponent::Line
      summary = DeckDetailComponent::SummaryCard.new(title: "Total", value: "1 carta", detail: "1 única · 100%")
      render DeckDetailComponent.new(
        title: "Sabbat V5 · PPower", kicker: "Deck Pré-Construído", note: "Lançamento em 26/10/2025", subtitle: "Toreador",
        badges: [ [ "Expansão", "Sabbat V5" ], [ "Código", "PPower" ], [ "Cripta", 1 ] ],
        search: DeckDetailComponent::Search.new(url: "#", q: ""),
        sections: [ DeckDetailComponent::Section.new(id: "precon-crypt", kind: "crypt", count: 1, title: "Cripta [1]", summary: [ summary ],
                                                     lines: [ line.new(count: 1, name: "Aaradhya", href: "#", types: [ "Vampire" ]) ]) ])
    end

    def twda_unresolved
      line = DeckDetailComponent::Line
      render DeckDetailComponent.new(
        title: "Deck", kicker: [ "2 GW · vencedor", "TWDA · Torneio" ], subtitle: "Pilotado por Ana · Biblioteca 2",
        summary_cards: [ DeckDetailComponent::InfoCard.new(title: "Evento & Data", rows: [ [ "Data", "01/05/2022" ] ]) ],
        sections: [ DeckDetailComponent::Section.new(id: "twda-library", title: "Biblioteca (2 cartas)",
                                                     lines: [ line.new(count: 2, name: "Ghost Card", note: "não resolvida", comment: "boa") ]) ])
    end
  end
end
