module Components
  class FormFieldComponentPreview < ViewComponent::Preview
    layout false

    def with_description
      render FormFieldComponent.new("q", label: "Busca", description: "Nome ou texto da carta")
    end

    def with_error
      render FormFieldComponent.new("email", "x", label: "E-mail", type: :email, error: "E-mail inválido")
    end
  end
end
