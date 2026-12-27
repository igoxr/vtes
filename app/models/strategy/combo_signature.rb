class Strategy
  # A set of key cards (and optional crypt conditions) that assigns its Combo
  # strategy before any score threshold or coverage (STRAT-15).
  class ComboSignature < ApplicationRecord
    AUDITED = %w[strategy_id name active position].freeze

    belongs_to :strategy, inverse_of: :combo_signatures
    has_many :signature_cards, class_name: "Strategy::SignatureCard", inverse_of: :combo_signature, dependent: :destroy
    has_many :crypt_requirements, class_name: "Strategy::CryptRequirement", inverse_of: :combo_signature, dependent: :destroy

    # New blank rows are ignored; an existing row is only removed by _destroy.
    accepts_nested_attributes_for :signature_cards, allow_destroy: true,
                                  reject_if: ->(attributes) { attributes["id"].blank? && attributes["card_id"].blank? }
    accepts_nested_attributes_for :crypt_requirements, allow_destroy: true,
                                  reject_if: ->(attributes) { attributes["id"].blank? && attributes["kind"].blank? }

    validates :name, presence: true
    validates :position, numericality: { only_integer: true, greater_than_or_equal_to: INTEGERS.min, less_than_or_equal_to: INTEGERS.max }

    # STRAT-26: what an admin submits; the seed skips these.
    with_options on: :admin do
      validates :name, uniqueness: true
      validate :strategy_is_combo, :active_has_a_card, :cards_are_distinct
    end

    # The flat values the configuration audit compares.
    def audit_snapshot
      fields = attributes.slice(*AUDITED)
      signature_cards.sort_by(&:id).each do |card|
        SignatureCard::AUDITED.each { fields["cards.#{card.id}.#{_1}"] = card[_1] }
      end
      crypt_requirements.sort_by(&:id).each do |requirement|
        CryptRequirement::AUDITED.each { fields["crypt_requirements.#{requirement.id}.#{_1}"] = requirement[_1] }
      end
      fields
    end

    private
      def kept_cards = signature_cards.reject(&:marked_for_destruction?)

      def strategy_is_combo
        errors.add(:strategy, :not_combo) if strategy && strategy.kind != "combo"
      end

      # Answer R2 "Exigir": an active signature needs at least one card.
      def active_has_a_card
        errors.add(:signature_cards, :required_card) if active && kept_cards.empty?
      end

      def cards_are_distinct
        errors.add(:signature_cards, :duplicate_card) if kept_cards.map(&:card_id).compact.tally.values.any? { _1 > 1 }
      end
  end
end
