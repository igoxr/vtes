class CardAttribute < ApplicationRecord
  CATEGORIES = %w[sect title trait].freeze

  belongs_to :card

  validates :category, inclusion: { in: CATEGORIES }
  validates :value, presence: true
end
