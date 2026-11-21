class CardSet < ApplicationRecord
  has_many :printings

  validates :abbrev, presence: true, uniqueness: true
  validates :vekn_id, uniqueness: true, allow_nil: true
end
