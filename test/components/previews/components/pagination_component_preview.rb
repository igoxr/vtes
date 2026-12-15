module Components
  class PaginationComponentPreview < ViewComponent::Preview
    layout false

    def both
      render PaginationComponent.new(label: "Paginação", previous_url: "?page=1", next_url: "?page=3", previous_label: "Anterior", next_label: "Próxima")
    end

    def first_page
      render PaginationComponent.new(label: "Paginação", next_url: "?page=2", previous_label: "Anterior", next_label: "Próxima")
    end
  end
end
