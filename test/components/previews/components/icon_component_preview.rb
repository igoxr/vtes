module Components
  class IconComponentPreview < ViewComponent::Preview
    layout false

    def default
      render IconComponent.new(:upload)
    end

    def large
      render IconComponent.new(:"log-out", size: 24)
    end
  end
end
