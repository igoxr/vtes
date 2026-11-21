class CreateCardAttributes < ActiveRecord::Migration[8.1]
  def change
    create_table :card_attributes do |t|
      t.references :card, null: false, index: false, foreign_key: { on_delete: :cascade }
      t.string :category, null: false
      t.string :value, null: false
      t.timestamps
      t.index [ :card_id, :category, :value ], unique: true
      t.index [ :category, :value ]
      t.check_constraint "category::text = ANY (ARRAY['sect'::text, 'title'::text, 'trait'::text])", name: "card_attributes_category"
    end
  end
end
