class Artist < ApplicationRecord
  has_many :card_artists
  has_many :cards, through: :card_artists

  validates :name, presence: true, uniqueness: true
end
