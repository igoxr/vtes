class CardType < ApplicationRecord
  has_many :card_card_types
  has_many :cards, through: :card_card_types

  validates :name, presence: true, uniqueness: true
end
