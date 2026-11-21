class Clan < ApplicationRecord
  has_many :card_clans
  has_many :cards, through: :card_clans

  validates :name, presence: true, uniqueness: true
end
