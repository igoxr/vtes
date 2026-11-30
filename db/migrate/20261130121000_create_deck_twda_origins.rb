# Snapshot of the TWDA deck a deck was copied from (USA-13/14, AD-015). The copy
# outlives its source: when the TWDA deck is pruned only the reference is nulled.
class CreateDeckTwdaOrigins < ActiveRecord::Migration[8.1]
  def change
    create_table :deck_twda_origins do |t|
      t.references :deck, null: false, index: { unique: true }, foreign_key: { on_delete: :cascade }
      t.references :twda_deck, null: true, foreign_key: { on_delete: :nullify }
      t.string :twda_external_id, null: false
      t.string :twda_name, null: false
      t.integer :unrecognized_cards, null: false
      t.integer :unrecognized_copies, null: false
      t.timestamps
      t.check_constraint "unrecognized_cards >= 0 AND unrecognized_copies >= unrecognized_cards",
        name: "deck_twda_origins_counts"
    end
  end
end
