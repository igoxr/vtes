class CreateTwdaDeckCards < ActiveRecord::Migration[8.1]
  def change
    # AD-012: card_id is nullable with ON DELETE SET NULL, so a catalog prune
    # never fails; the line keeps its source id and printed snapshot.
    create_table :twda_deck_cards do |t|
      t.references :twda_deck, null: false, index: false, foreign_key: { to_table: :twda_decks, on_delete: :cascade }
      t.references :card, index: false, foreign_key: { on_delete: :nullify }
      t.integer :external_card_id, null: false
      t.string :kind, null: false
      t.integer :count, null: false
      t.integer :position, null: false
      t.string :printed_name, null: false
      t.string :suffix
      t.string :unicity_suffix
      t.string :card_types
      t.text :comment
      t.timestamps
      t.index [ :twda_deck_id, :external_card_id ], unique: true, name: "index_twda_deck_cards_on_deck_and_external_card"
      t.index [ :card_id, :twda_deck_id ], name: "index_twda_deck_cards_on_card_and_deck"
    end

    add_check_constraint :twda_deck_cards, "kind IN ('crypt', 'library')", name: "twda_deck_cards_kind"
    add_check_constraint :twda_deck_cards, "count BETWEEN 1 AND 999", name: "twda_deck_cards_count"
  end
end
