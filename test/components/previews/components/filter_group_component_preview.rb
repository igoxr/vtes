module Components
  class FilterGroupComponentPreview < ViewComponent::Preview
    layout false

    def default
      render(FilterGroupComponent.new(label: "Clãs")) { "Chips aqui" }
    end

    def scrolling
      render(FilterGroupComponent.new(label: "Artistas", scroll: true)) { "Chips aqui" }
    end
  end
end
