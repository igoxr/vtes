class CreateCards < ActiveRecord::Migration[8.1]
  def change
    # The primary key is the official VEKN ID, so it has no sequence.
    create_table :cards, id: :bigint, default: nil do |t|
      t.string :kind, null: false
      t.string :name, null: false
      t.string :aka
      t.string :card_type, null: false
      t.text :text, null: false, default: ""
      t.text :flavor_text
      t.string :name_search, null: false, default: ""
      t.text :text_search, null: false, default: ""
      t.string :banned
      t.string :path

      # crypt
      t.integer :capacity
      t.string :crypt_group
      t.boolean :advanced, null: false, default: false

      # library
      t.string :pool_cost
      t.string :blood_cost
      t.string :conviction_cost
      t.boolean :burn_option, null: false, default: false
      t.string :requirement
      t.string :library_capacity

      t.timestamps
    end

    add_index :cards, [ :kind, :name_search ]
    add_check_constraint :cards, "kind::text = ANY (ARRAY['crypt'::text, 'library'::text])", name: "cards_kind"
    add_check_constraint :cards,
      "(kind = 'crypt' AND pool_cost IS NULL AND blood_cost IS NULL AND conviction_cost IS NULL) OR " \
      "(kind = 'library' AND capacity IS NULL AND crypt_group IS NULL)",
      name: "cards_kind_columns"
  end
end
