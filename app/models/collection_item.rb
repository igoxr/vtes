# One inventory line: a user's quantity of a printing in a condition and
# language (AD-005). Empty condition and language mean "not informed".
class CollectionItem < ApplicationRecord
  CONDITIONS = %w[near_mint lightly_played moderately_played heavily_played damaged].freeze
  LANGUAGES = %w[en pt es fr de it].freeze
  QUANTITY_RANGE = 1..9_999

  belongs_to :user
  belongs_to :printing

  validates :quantity, numericality: { only_integer: true, in: QUANTITY_RANGE }
  validates :condition, inclusion: { in: [ "" ] + CONDITIONS }
  validates :language, inclusion: { in: [ "" ] + LANGUAGES }
  validates :printing_id, uniqueness: { scope: %i[user_id condition language] }

  # Card, set and ordering shared by the listing and the export (COL-03, COL-09).
  scope :listing, -> {
    includes(printing: [ :card, :card_set ])
      .joins(printing: [ :card, :card_set ])
      .order(Arel.sql("cards.name, card_sets.release_date NULLS LAST, collection_items.condition, collection_items.language, collection_items.id"))
  }

  # The uniqueness validation can pass in two concurrent requests; the unique
  # index then rejects the second write, reported as the same validation error.
  def save(**)
    super
  rescue ActiveRecord::RecordNotUnique
    errors.add(:printing_id, :taken)
    false
  end

  # One step up or down, written only while the result stays in QUANTITY_RANGE (LAY-37): a single
  # conditional UPDATE, so two concurrent clicks cannot leave the range. false writes nothing.
  def step_quantity(step)
    self.class.where(id:).where("quantity + ? BETWEEN ? AND ?", step, QUANTITY_RANGE.begin, QUANTITY_RANGE.end)
        .update_all([ "quantity = quantity + ?, updated_at = ?", step, Time.current ]) == 1
  end

  # Adds to the user's item with the same key or builds a new one. Returns the
  # record, persisted or carrying errors (a sum past the maximum is rejected).
  def self.add(user:, printing:, quantity:, condition: "", language: "")
    item = user.collection_items.find_or_initialize_by(printing:, condition: condition.to_s, language: language.to_s)
    amount = Integer(quantity.to_s, 10, exception: false)

    if item.persisted? && amount && QUANTITY_RANGE.cover?(amount)
      item.quantity += amount
    else
      item.quantity = quantity
    end
    item.save
    item
  end
end
