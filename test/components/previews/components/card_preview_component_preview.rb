module Components
  class CardPreviewComponentPreview < ViewComponent::Preview
    layout false

    # The panel and one <template> per card; the page that holds it gives the card-preview controller.
    def default
      card = Card.new(id: 920_100, kind: :crypt, name: "Aaradhya", card_type: "Vampire", capacity: 7, crypt_group: "2")
      render CardPreviewComponent.new(entries: [
        CardPreviewComponent::Entry.new(id: "card-preview-template-0", card:, types: [ "Vampire" ], footer_label: "Cópias no deck", footer_value: 2)
      ])
    end
  end
end
