class CardSet < ApplicationRecord
  has_many :printings
  has_many :precons

  validates :abbrev, presence: true, uniqueness: true
  validates :vekn_id, uniqueness: true, allow_nil: true
end
