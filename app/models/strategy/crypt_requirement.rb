class Strategy
  # A crypt condition of a signature: `any` resolved crypt card, a `card` ID, or
  # a `clan`, `title` or `discipline` (any level) of a resolved crypt card.
  class CryptRequirement < ApplicationRecord
    KINDS = %w[any card clan title discipline].freeze
    AUDITED = %w[kind value].freeze

    belongs_to :combo_signature, class_name: "Strategy::ComboSignature", inverse_of: :crypt_requirements

    # A blank value is no value: `any` takes none, the database refuses "".
    normalizes :value, with: ->(value) { value.strip.presence }

    validates :kind, inclusion: { in: KINDS }

    # STRAT-26: `any` has no value, every other kind needs one, and a `card`
    # value resolves to a crypt card of the catalog.
    with_options on: :admin do
      validates :value, absence: true, if: -> { kind == "any" }
      validates :value, presence: true, unless: -> { kind == "any" }
      validate :card_is_in_crypt, if: -> { kind == "card" && value.present? }
    end

    private
      def card_is_in_crypt
        errors.add(:value, :unresolved_crypt_card) unless value.match?(/\A\d+\z/) && Card.crypt.exists?(id: value.to_i)
      end
  end
end
