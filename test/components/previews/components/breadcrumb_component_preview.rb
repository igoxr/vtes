module Components
  class BreadcrumbComponentPreview < ViewComponent::Preview
    layout false

    def home
      render BreadcrumbComponent.new
    end

    def card
      render BreadcrumbComponent.new(items: [ [ "Cripta", "/cards?kind=crypt" ], [ "Aaradhya, The Callous Tyrant", nil ] ])
    end
  end
end
