class CreateCardLookups < ActiveRecord::Migration[8.1]
  def change
    create_table :clans do |t|
      t.string :name, null: false
      t.timestamps
      t.index :name, unique: true
    end

    create_table :card_types do |t|
      t.string :name, null: false
      t.timestamps
      t.index :name, unique: true
    end

    create_table :artists do |t|
      t.string :name, null: false
      t.timestamps
      t.index :name, unique: true
    end

    create_table :card_clans do |t|
      t.references :card, null: false, index: false, foreign_key: { on_delete: :cascade }
      t.references :clan, null: false, foreign_key: true
      t.timestamps
      t.index [ :card_id, :clan_id ], unique: true
    end

    create_table :card_card_types do |t|
      t.references :card, null: false, index: false, foreign_key: { on_delete: :cascade }
      t.references :card_type, null: false, foreign_key: true
      t.timestamps
      t.index [ :card_id, :card_type_id ], unique: true
    end

    create_table :card_artists do |t|
      t.references :card, null: false, index: false, foreign_key: { on_delete: :cascade }
      t.references :artist, null: false, foreign_key: true
      t.integer :position, null: false
      t.timestamps
      t.index [ :card_id, :artist_id ], unique: true
    end
  end
end
