module Components
  class BadgeComponentPreview < ViewComponent::Preview
    layout false

    def default
      render BadgeComponent.new("Novo")
    end

    def outline
      render BadgeComponent.new("Rascunho", variant: :outline)
    end

    def tones
      render BadgeComponent.new("Biblioteca", tone: :library)
    end
  end
end
