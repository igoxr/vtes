module Components
  class DeckDetailComponentPreview < ViewComponent::Preview
    layout false

    def precon
      line = DeckDetailComponent::Line
      render DeckDetailComponent.new(
        title: "Sabbat V5 · PPower", badges: [ [ "Expansão", "Sabbat V5" ], [ "Código", "PPower" ], [ "Cripta", 1 ] ],
        summary: [ [ "Lançamento", "26/10/2025" ] ],
        sections: [ DeckDetailComponent::Section.new(id: "precon-crypt", title: "Cripta (1 carta)",
                                                     lines: [ line.new(count: 1, name: "Aaradhya", href: "#", types: [ "Vampire" ]) ]) ])
    end

    def twda_unresolved
      line = DeckDetailComponent::Line
      render DeckDetailComponent.new(
        title: "Deck", badges: [ [ "Evento", "Torneio" ], [ "Jogador", "Ana" ] ],
        sections: [ DeckDetailComponent::Section.new(id: "twda-library", title: "Biblioteca (2 cartas)",
                                                     lines: [ line.new(count: 2, name: "Ghost Card", note: "não resolvida", comment: "boa") ]) ])
    end
  end
end
