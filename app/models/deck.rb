# A user's deck: name and visibility. Private unless the owner publishes it.
class Deck < ApplicationRecord
  NAME_LENGTH = 1..100

  belongs_to :user
  has_many :deck_cards, dependent: :delete_all

  validates :name, presence: true
  validates :name, length: { in: NAME_LENGTH }, format: { with: /\A[^\r\n]+\z/ }, allow_blank: true

  # Decks a viewer may read: every public one plus, when signed in, their own.
  scope :visible_to, ->(user) { user ? where(public: true).or(where(user_id: user.id)) : where(public: true) }

  # Lines with what legality, statistics and the listing read from each card.
  def lines
    deck_cards.includes(card: [ :clans, :card_types, { card_discipline_requirements: :discipline } ])
  end

  def to_param
    "#{id}-#{name.parameterize}"
  end
end
