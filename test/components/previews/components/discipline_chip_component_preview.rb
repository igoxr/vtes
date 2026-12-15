module Components
  class DisciplineChipComponentPreview < ViewComponent::Preview
    layout false

    def unselected
      render DisciplineChipComponent.new(name: "Animalism", abbrev: "ani", param: "disciplines")
    end

    def basic
      render DisciplineChipComponent.new(name: "Animalism", abbrev: "ani", param: "disciplines", selected: [ "ani" ])
    end

    def superior
      render DisciplineChipComponent.new(name: "Animalism", abbrev: "ani", param: "disciplines", selected: [ "ANI" ])
    end

    def read_only
      render DisciplineChipComponent.new(name: "Auspex", abbrev: "aus", level: :superior)
    end

    def basic_only
      render DisciplineChipComponent.new(name: "Defense", abbrev: "def", param: "disciplines", levels: %i[basic])
    end
  end
end
