class CreatePrintings < ActiveRecord::Migration[8.1]
  def change
    # AD-005: one printing per card and set; segments keep every distribution.
    create_table :printings do |t|
      t.references :card, null: false, index: false, foreign_key: { on_delete: :cascade }
      t.references :card_set, null: false, foreign_key: true
      t.timestamps
      t.index [ :card_id, :card_set_id ], unique: true
    end

    create_table :printing_segments do |t|
      t.references :printing, null: false, index: false, foreign_key: { on_delete: :cascade }
      t.integer :position, null: false
      t.string :code, null: false, default: ""
      t.string :quantity
      t.timestamps
      t.index [ :printing_id, :position ], unique: true
    end
  end
end
