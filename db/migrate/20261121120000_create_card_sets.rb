class CreateCardSets < ActiveRecord::Migration[8.1]
  def change
    enable_extension "unaccent"

    create_table :card_sets do |t|
      t.integer :vekn_id
      t.string :abbrev, null: false
      t.string :full_name
      t.date :release_date
      t.string :company
      t.boolean :derived, null: false, default: false

      t.timestamps
    end

    add_index :card_sets, :abbrev, unique: true
    add_index :card_sets, :vekn_id, unique: true, where: "vekn_id IS NOT NULL"
  end
end
