module Components
  class StatBoxComponentPreview < ViewComponent::Preview
    layout false

    Badge = StatBoxComponent::Badge

    def default
      render StatBoxComponent.new(id: "preview-crypt", title: "Cripta", icon: :person, aside: "Grupos 6–7",
                                  badges: [ Badge.new(label: "Cripta:", value: 84), Badge.new(label: "Capacidade média", value: "6,70", accent: true, seal: true) ]) do
        "Conteúdo da caixa"
      end
    end

    def without_badges
      render StatBoxComponent.new(id: "preview-library", title: "Biblioteca", icon: :copy) { "Conteúdo da caixa" }
    end
  end
end
