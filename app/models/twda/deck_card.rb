module Twda
  # One line of a TWDA deck. `card_id` is nil when the source card is not (or no
  # longer) in the catalog; the source id and printed snapshot are always kept.
  class DeckCard < ApplicationRecord
    belongs_to :deck, class_name: "Twda::Deck", foreign_key: :twda_deck_id, inverse_of: :deck_cards
    belongs_to :card, optional: true

    # Derived from card_id so it stays true after a catalog prune.
    def resolved? = card_id.present?

    def section = kind
  end
end
