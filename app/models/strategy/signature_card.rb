class Strategy
  # A required card of a signature. Cards of the same `alternative_group` are
  # alternatives: any one of them with `min_quantity` copies satisfies the group.
  class SignatureCard < ApplicationRecord
    AUDITED = %w[card_id min_quantity alternative_group].freeze

    belongs_to :combo_signature, class_name: "Strategy::ComboSignature", inverse_of: :signature_cards

    validates :card_id, numericality: { only_integer: true }
    validates :alternative_group, numericality: { only_integer: true, greater_than_or_equal_to: INTEGERS.min, less_than_or_equal_to: INTEGERS.max }
    validates :min_quantity, numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: INTEGERS.max }
    # STRAT-26: the ID resolves to a library card of the catalog.
    validate :card_is_in_library, on: :admin

    private
      def card_is_in_library
        errors.add(:card_id, :unresolved_library_card) if card_id.present? && !Card.library.exists?(id: card_id)
      end
  end
end
