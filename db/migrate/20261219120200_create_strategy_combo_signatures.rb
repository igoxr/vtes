class CreateStrategyComboSignatures < ActiveRecord::Migration[8.1]
  def change
    create_table :strategy_combo_signatures do |t|
      t.references :strategy, null: false, foreign_key: { on_delete: :restrict }
      t.string :name, null: false
      t.boolean :active, null: false, default: true
      t.integer :position, null: false
      t.timestamps
      t.index :name, unique: true
    end

    # card_id is a VEKN ID without a foreign key: the seed runs on an empty catalog.
    create_table :strategy_signature_cards do |t|
      t.references :combo_signature, null: false, foreign_key: { to_table: :strategy_combo_signatures, on_delete: :cascade }
      t.integer :card_id, null: false
      t.integer :min_quantity, null: false
      t.integer :alternative_group, null: false
      t.timestamps
      t.index %i[combo_signature_id card_id], unique: true
      t.check_constraint "min_quantity >= 1", name: "strategy_signature_cards_min_quantity"
    end

    create_table :strategy_crypt_requirements do |t|
      t.references :combo_signature, null: false, foreign_key: { to_table: :strategy_combo_signatures, on_delete: :cascade }
      t.string :kind, null: false
      t.string :value
      t.timestamps
      t.check_constraint "kind IN ('any', 'card', 'clan', 'title', 'discipline')", name: "strategy_crypt_requirements_kind"
      t.check_constraint "(kind = 'any') = (value IS NULL)", name: "strategy_crypt_requirements_value"
    end
  end
end
