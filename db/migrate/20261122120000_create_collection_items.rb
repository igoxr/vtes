class CreateCollectionItems < ActiveRecord::Migration[8.1]
  def change
    # AD-005: one item per user, printing, condition and language. Condition and
    # language are '' (not NULL) when not informed, so the unique key holds on
    # PostgreSQL 14. The printing FK is RESTRICT (AD-009).
    create_table :collection_items do |t|
      t.references :user, null: false, index: false, foreign_key: { on_delete: :cascade }
      t.references :printing, null: false, foreign_key: { on_delete: :restrict }
      t.integer :quantity, null: false
      t.string :condition, null: false, default: ""
      t.string :language, null: false, default: ""
      t.timestamps
      t.index [ :user_id, :printing_id, :condition, :language ], unique: true, name: "index_collection_items_on_key"
    end

    add_check_constraint :collection_items, "quantity BETWEEN 1 AND 9999", name: "collection_items_quantity"
    add_check_constraint :collection_items,
      "condition IN ('', 'near_mint', 'lightly_played', 'moderately_played', 'heavily_played', 'damaged')",
      name: "collection_items_condition"
    add_check_constraint :collection_items,
      "language IN ('', 'en', 'pt', 'es', 'fr', 'de', 'it')",
      name: "collection_items_language"
  end
end
