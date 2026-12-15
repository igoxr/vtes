module Components
  class NavTabsComponentPreview < ViewComponent::Preview
    layout false

    def tabs
      render NavTabsComponent.new([ [ "Todos", "#todos", true ], [ "Novos", "#novos", false ] ], label: "Filtro de status")
    end

    def pills
      render NavTabsComponent.new([ [ "Todos", "#todos", false ], [ "Novos", "#novos", true ] ], label: "Filtro de status", style: :pills)
    end
  end
end
