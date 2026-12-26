class Printing < ApplicationRecord
  belongs_to :card
  belongs_to :card_set
  belongs_to :source, optional: true
  has_many :printing_segments, -> { order(:position) }
  has_many :collection_items

  # Not retired by an import (SRC-04, SRC-09).
  scope :active, -> { where(retired_at: nil) }
end
