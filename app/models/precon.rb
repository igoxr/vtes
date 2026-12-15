# A bundle or preconstructed deck: one (set, segment code) of the VEKN Set
# column, with the cards and quantities that segment lists (AD-046). Written
# only by catalog:import.
class Precon < ApplicationRecord
  belongs_to :card_set
  has_many :precon_cards
  has_many :cards, through: :precon_cards

  def to_param = slug

  # The source names the set, not the segment: "<set full name> · <code>" (Q9).
  def label
    "#{card_set.full_name.presence || card_set.abbrev} · #{code}"
  end
end
