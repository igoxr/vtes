class CreateDeckCards < ActiveRecord::Migration[8.1]
  def change
    # AD-010: a line is a logical card (not a printing). The card FK is RESTRICT
    # so a catalog reimport cannot silently drop a card a deck uses.
    create_table :deck_cards do |t|
      t.references :deck, null: false, index: false, foreign_key: { on_delete: :cascade }
      t.references :card, null: false, foreign_key: { on_delete: :restrict }
      t.integer :quantity, null: false
      t.timestamps
      t.index [ :deck_id, :card_id ], unique: true
    end

    add_check_constraint :deck_cards, "quantity BETWEEN 1 AND 999", name: "deck_cards_quantity"
  end
end
