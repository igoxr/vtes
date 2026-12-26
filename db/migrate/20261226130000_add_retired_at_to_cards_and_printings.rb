class AddRetiredAtToCardsAndPrintings < ActiveRecord::Migration[8.1]
  def change
    # A card or printing absent from its source is retired, never deleted (SRC-04).
    add_column :cards, :retired_at, :datetime
    add_column :printings, :retired_at, :datetime
  end
end
