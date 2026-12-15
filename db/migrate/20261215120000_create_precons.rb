class CreatePrecons < ActiveRecord::Migration[8.1]
  def change
    # One bundle/precon per (set, segment code) of the VEKN Set column (AD-046);
    # both tables are rebuilt by catalog:import and cascade with the catalog.
    create_table :precons do |t|
      t.references :card_set, null: false, index: false, foreign_key: { on_delete: :cascade }
      t.string :code, null: false
      t.string :slug, null: false
      t.timestamps
    end
    add_index :precons, %i[card_set_id code], unique: true
    add_index :precons, :slug, unique: true

    create_table :precon_cards do |t|
      t.references :precon, null: false, index: false, foreign_key: { on_delete: :cascade }
      t.references :card, null: false, foreign_key: { on_delete: :cascade }
      t.integer :quantity, null: false
      t.timestamps
    end
    add_index :precon_cards, %i[precon_id card_id], unique: true
  end
end
