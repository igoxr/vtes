module Components
  class KrcgIconComponentPreview < ViewComponent::Preview
    layout false

    def discipline
      render KrcgIconComponent.discipline("pot")
    end

    def superior_with_label
      render KrcgIconComponent.discipline("pot", level: :superior, label: "Potence superior")
    end

    def card_type
      render KrcgIconComponent.card_type("Combat", label: "Combat")
    end
  end
end
