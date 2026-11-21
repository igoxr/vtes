class CardClan < ApplicationRecord
  belongs_to :card
  belongs_to :clan
end
