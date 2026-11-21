module Catalog
  # One problem found while importing the VEKN ZIP. `key` names the problem
  # (it becomes an I18n key); the other fields locate it in the source.
  ImportError = Data.define(:key, :file, :line, :card_id, :value) do
    def initialize(key:, file: nil, line: nil, card_id: nil, value: nil)
      super
    end
  end
end
