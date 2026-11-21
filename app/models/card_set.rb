class CardSet < ApplicationRecord
  validates :abbrev, presence: true, uniqueness: true
  validates :vekn_id, uniqueness: true, allow_nil: true
end
