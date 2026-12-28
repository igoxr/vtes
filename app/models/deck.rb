# A user's deck: name and visibility. Private unless the owner publishes it.
class Deck < ApplicationRecord
  NAME_LENGTH = 1..100

  belongs_to :user
  # The chosen format; none means the default one (FMT-05, FMT-11).
  belongs_to :deck_format, class_name: "Format", foreign_key: :format_id, optional: true
  has_many :deck_cards, dependent: :delete_all
  has_one :twda_origin, class_name: "Deck::TwdaOrigin", dependent: :delete, inverse_of: :deck
  belongs_to :auto_strategy, class_name: "Strategy", optional: true
  belongs_to :corrected_strategy, class_name: "Strategy", optional: true

  validates :name, presence: true
  validates :name, length: { in: NAME_LENGTH }, format: { with: /\A[^\r\n]+\z/ }, allow_blank: true

  validate :format_has_a_ruleset, if: -> { format_id_changed? && format_id.present? }

  # A change of format changes what the deck is judged by (FMT-12).
  after_update :judged_content_changed!, if: :saved_change_to_format_id?

  # Decks a viewer may read: every public one plus, when signed in, their own.
  scope :visible_to, ->(user) { user ? where(public: true).or(where(user_id: user.id)) : where(public: true) }

  # The current ruleset the deck is judged by.
  def ruleset = (deck_format || Format.default)&.current_ruleset

  # Lines with what legality, statistics and the listing read from each card.
  def lines
    deck_cards.includes(card: [ :clans, :card_types, { card_disciplines: :discipline }, { card_discipline_requirements: :discipline } ])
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
      judged_content_changed!
    end
    deck_cards.reset
  end

  # The owner changed the lines or the format: record what the deck is now
  # validated against (FMT-17) and recompute its strategy, inside the caller's
  # transaction.
  def judged_content_changed!
    record_validation!
    reclassify_strategy!
  end

  def record_validation!
    update_columns(validated_ruleset_id: ruleset&.id, validated_banlist_id: Banlist.current&.id, validated_at: Time.current)
  end

  # A newer ruleset or banlist than the recorded one (FMT-06). A deck never
  # recorded has nothing to be outdated.
  def validation_outdated?
    return false unless validated_ruleset_id

    validated_ruleset_id != ruleset&.id || validated_banlist_id != Banlist.current&.id
  end

  # Recomputes the automatic strategy from the stored lines inside the caller's
  # transaction, so a failure rolls the line write back with it (STRAT-31).
  def reclassify_strategy!
    Deck::StrategyClassification.new(self).call
  end

  # Only a deck classified as eligible shows a category; an ineligible one
  # hides both values and keeps a manual correction suspended (STRAT-27).
  def strategy_visible? = strategy_state == "classified"

  def strategy_corrected? = strategy_visible? && self[:strategy_corrected]

  # The correction when there is one (nil is "Sem estratégia definida"),
  # otherwise the automatic value; nil while the category is hidden.
  def effective_strategy
    return unless strategy_visible?

    self[:strategy_corrected] ? corrected_strategy : auto_strategy
  end

  def to_param
    "#{id}-#{name.parameterize}"
  end

  private
    def format_has_a_ruleset
      errors.add(:format_id, :inclusion) unless deck_format&.current_ruleset
    end
end
