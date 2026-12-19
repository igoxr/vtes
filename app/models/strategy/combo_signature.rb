class Strategy
  # A set of key cards (and optional crypt conditions) that assigns its Combo
  # strategy before any score threshold or coverage (STRAT-15).
  class ComboSignature < ApplicationRecord
    belongs_to :strategy, inverse_of: :combo_signatures
    has_many :signature_cards, class_name: "Strategy::SignatureCard", inverse_of: :combo_signature, dependent: :destroy
    has_many :crypt_requirements, class_name: "Strategy::CryptRequirement", inverse_of: :combo_signature, dependent: :destroy

    validates :name, presence: true
    validates :position, numericality: { only_integer: true }
  end
end
