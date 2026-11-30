# A user's deck: name and visibility. Private unless the owner publishes it.
class Deck < ApplicationRecord
  NAME_LENGTH = 1..100

  belongs_to :user
  has_many :deck_cards, dependent: :delete_all
  has_one :twda_origin, class_name: "Deck::TwdaOrigin", dependent: :delete, inverse_of: :deck

  validates :name, presence: true
  validates :name, length: { in: NAME_LENGTH }, format: { with: /\A[^\r\n]+\z/ }, allow_blank: true

  # Decks a viewer may read: every public one plus, when signed in, their own.
  scope :visible_to, ->(user) { user ? where(public: true).or(where(user_id: user.id)) : where(public: true) }

  # Lines with what legality, statistics and the listing read from each card.
  def lines
    deck_cards.includes(card: [ :clans, :card_types, { card_discipline_requirements: :discipline } ])
  end

  # Replaces every line by the given { card_id => quantity } under the deck lock
  # (text import confirm, DECK-17). An invalid row raises and rolls everything
  # back, keeping the previous lines. Bulk SQL skips `touch: true`, so touch here.
  def replace_lines!(quantities_by_card_id)
    with_lock(requires_new: true) do
      deck_cards.delete_all
      now = Time.current
      rows = quantities_by_card_id.map { |card_id, quantity| { deck_id: id, card_id:, quantity:, created_at: now, updated_at: now } }
      DeckCard.insert_all!(rows) if rows.any?
      touch
    end
    deck_cards.reset
  end

  def to_param
    "#{id}-#{name.parameterize}"
  end
end
