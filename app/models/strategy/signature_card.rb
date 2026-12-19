class Strategy
  # A required card of a signature. Cards of the same `alternative_group` are
  # alternatives: any one of them with `min_quantity` copies satisfies the group.
  class SignatureCard < ApplicationRecord
    belongs_to :combo_signature, class_name: "Strategy::ComboSignature", inverse_of: :signature_cards

    validates :card_id, :alternative_group, numericality: { only_integer: true }
    validates :min_quantity, numericality: { only_integer: true, greater_than_or_equal_to: 1 }
  end
end
