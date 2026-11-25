module Twda
  # Archetype tag: one discipline abbreviation per deck (textual snapshot).
  class ArchetypeDiscipline < ApplicationRecord
    belongs_to :deck, class_name: "Twda::Deck", foreign_key: :twda_deck_id, inverse_of: :archetype_disciplines

    validates :discipline_abbrev, presence: true
  end
end
