class CardDisciplineRequirement < ApplicationRecord
  belongs_to :card
  belongs_to :discipline

  validates :group, presence: true
end
