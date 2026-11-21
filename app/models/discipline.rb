class Discipline < ApplicationRecord
  has_many :card_disciplines
  has_many :card_discipline_requirements

  validates :abbrev, :name, presence: true, uniqueness: true
end
