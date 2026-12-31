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
      # [label, value] of what the text mode tells of a card, leaving out what it has not: the clans with their
      # icons, the group as "G7" ("ANY" stays), the capacity and the disciplines, with their icons (LAY-86).
      def attributes(card)
        group = card.crypt_group.presence
        [
          [ t("deck_detail.preview.capacity"), card.capacity ],
          [ t("deck_detail.preview.clan"), clans(card) ],
          [ t("deck_detail.preview.group"), (group.match?(/\A\d+\z/) ? "G#{group}" : group if group) ],
          [ t("deck_detail.preview.disciplines"), disciplines(card) ]
        ].reject { |_, value| value.blank? }
      end

      def clans(card)
        safe_join(card.clans.map { |clan| safe_join([ helpers.dimension_icon("clan", clan.name), clan.name ]) }, ", ")
      end

      # Disciplines a vampire has, at its level, or the ones a library card asks for.
      def disciplines(card)
        return helpers.crypt_line_disciplines(card) if card.crypt?

        names = card.card_discipline_requirements.map { _1.discipline.name }.uniq.sort
        safe_join(names.map { |name| helpers.icon_label(helpers.discipline_name_icon(name), name) }, ", ")
      end
  end
end
