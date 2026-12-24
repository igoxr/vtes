module Components
  # The card preview of a deck list (LAY-39, LAY-74), apart from the lists: the panel the pointer, focus or
  # the "Prévia" button fills from one <template> per card. Nothing is drawn without entries. The page
  # that holds it gives the root `data-controller="card-preview"`.
  class CardPreviewComponent < ApplicationComponent
    # `id` is the template's; `types` the card's types; the footer is a label and its value
    # ("Cópias no deck" and the quantity, "Presença TWDA" and the frequency).
    Entry = Data.define(:id, :card, :types, :footer_label, :footer_value)

    def initialize(entries:, id: "card-preview")
      @entries = entries
      @id = id
    end

    def render? = @entries.any?

    private
      # Disciplines a vampire has, or the ones a library card asks for.
      def disciplines(card)
        card.crypt? ? card.card_disciplines.map { _1.discipline.name }.sort : card.card_discipline_requirements.map { _1.discipline.name }.uniq.sort
      end
  end
end
