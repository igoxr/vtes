class Printing < ApplicationRecord
  belongs_to :card
  belongs_to :card_set
  has_many :printing_segments, -> { order(:position) }
end
