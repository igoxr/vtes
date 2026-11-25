module Twda
  # One problem found while importing the TWDA JSON. `key` names the problem (it
  # becomes an I18n key); the other fields locate it by deck, card and field.
  ImportError = Data.define(:key, :deck_id, :card_id, :field, :value, :count) do
    def initialize(key:, deck_id: nil, card_id: nil, field: nil, value: nil, count: nil)
      super
    end
  end
end
