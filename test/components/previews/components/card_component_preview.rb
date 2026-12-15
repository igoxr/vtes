module Components
  class CardComponentPreview < ViewComponent::Preview
    layout false

    def library
      render CardComponent.new(tone: :library) do |card|
        card.with_header(title: "Biblioteca", description: "Cartas de jogador")
        card.with_body { "Busque cartas de biblioteca." }
        card.with_footer { "Rodapé" }
      end
    end

    def untoned
      render(CardComponent.new) { "Conteúdo livre" }
    end
  end
end
