module Components
  class ToggleChipComponentPreview < ViewComponent::Preview
    layout false

    def checkbox
      render(ToggleChipComponent.new(name: "clans", value: "Brujah", id: "clans-0", checked: true)) { "Brujah" }
    end

    def radio
      render(ToggleChipComponent.new(name: "set_mode", value: "any", id: "set_mode-0", multiple: false)) { "Qualquer" }
    end
  end
end
