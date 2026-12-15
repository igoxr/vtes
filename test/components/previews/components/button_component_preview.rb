module Components
  class ButtonComponentPreview < ViewComponent::Preview
    layout false

    def primary
      render ButtonComponent.new("Buscar", type: "submit")
    end

    def destructive
      render ButtonComponent.new("Excluir", variant: :destructive)
    end

    def link
      render ButtonComponent.new("Ver catálogo", href: "/cards", variant: :outline, size: :sm)
    end

    def disabled
      render ButtonComponent.new("Salvar", type: "submit", disabled: true)
    end
  end
end
