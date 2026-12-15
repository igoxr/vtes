module Components
  class ToggleGroupComponentPreview < ViewComponent::Preview
    layout false

    def multiple
      render ToggleGroupComponent.new("kind", [ [ "Biblioteca", "library" ], [ "Cripta", "crypt" ] ], [ "library" ], label: "Tipo")
    end

    def single
      render ToggleGroupComponent.new("kind", [ [ "Biblioteca", "library" ], [ "Cripta", "crypt" ] ], "crypt", label: "Tipo", type: :single)
    end
  end
end
