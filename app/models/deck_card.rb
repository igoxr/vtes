# One deck line: a quantity of a logical card (AD-010), at most one line per card.
class DeckCard < ApplicationRecord
  QUANTITY_RANGE = 1..999

  belongs_to :deck, touch: true
  belongs_to :card

  validates :quantity, numericality: { only_integer: true, in: QUANTITY_RANGE }
  validates :card_id, uniqueness: { scope: :deck_id }

  # Inside the save/destroy transaction: a classifier failure undoes the line
  # write too (STRAT-27, STRAT-31). The deck row is locked before the line is
  # written, so concurrent writes to the same deck run one after the other and
  # each classification reads every line committed before it.
  before_save :lock_deck
  before_destroy :lock_deck
  after_save { deck.judged_content_changed! }
  after_destroy { deck.judged_content_changed! }

  # The uniqueness validation can pass in two concurrent requests; the unique
  # index then rejects the second write, reported as the same validation error.
  def save(**)
    super
  rescue ActiveRecord::RecordNotUnique
    errors.add(:card_id, :taken)
    false
  end

  # "crypt" or "library".
  def section
    card.kind
  end

  # Adds to the deck's line for the card or builds a new one, under the deck lock.
  # Returns the record, persisted or carrying errors (a sum past the maximum is
  # rejected and the stored quantity stays).
  def self.add(deck:, card:, quantity:)
    deck.with_lock do
      line = deck.deck_cards.find_or_initialize_by(card:)
      amount = Integer(quantity.to_s, 10, exception: false)

      if line.persisted? && amount && QUANTITY_RANGE.cover?(amount)
        line.quantity += amount
      else
        line.quantity = quantity
      end
      line.save
      line
    end
  end

  private
    # SELECT ... FOR UPDATE on the deck row, held until the transaction ends.
    def lock_deck
      Deck.where(id: deck_id).lock.pluck(:id)
    end
end
