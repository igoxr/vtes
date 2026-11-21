class Card < ApplicationRecord
  enum :kind, { crypt: "crypt", library: "library" }

  validates :name, :card_type, presence: true

  def to_param
    "#{id}-#{name.parameterize}"
  end
end
