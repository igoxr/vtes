# Frozen snapshot of the TWDA deck a deck was copied from: written once with the
# copy and never recomputed (USA-15, AD-015). `twda_deck` becomes nil when that
# deck leaves the source (USA-19). Numbers are guarded by database CHECKs only.
class Deck::TwdaOrigin < ApplicationRecord
  self.table_name = "deck_twda_origins"

  belongs_to :deck, class_name: "::Deck", inverse_of: :twda_origin
  belongs_to :twda_deck, class_name: "Twda::Deck", optional: true

  attr_readonly :twda_external_id, :twda_name, :unrecognized_cards, :unrecognized_copies

  def badge? = unrecognized_cards.positive?
end
