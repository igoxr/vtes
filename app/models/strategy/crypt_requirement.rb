class Strategy
  # A crypt condition of a signature: `any` resolved crypt card, a `card` ID, or
  # a `clan`, `title` or `discipline` (any level) of a resolved crypt card.
  class CryptRequirement < ApplicationRecord
    KINDS = %w[any card clan title discipline].freeze

    belongs_to :combo_signature, class_name: "Strategy::ComboSignature", inverse_of: :crypt_requirements

    validates :kind, inclusion: { in: KINDS }
  end
end
