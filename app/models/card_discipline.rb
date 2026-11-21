class CardDiscipline < ApplicationRecord
  LEVELS = %w[inferior superior].freeze

  belongs_to :card
  belongs_to :discipline

  validates :level, inclusion: { in: LEVELS }
end
