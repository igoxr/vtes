class CreateDisciplines < ActiveRecord::Migration[8.1]
  def change
    create_table :disciplines do |t|
      t.string :abbrev, null: false
      t.string :name, null: false
      t.timestamps
      t.index :abbrev, unique: true
      t.index :name, unique: true
    end

    # Crypt card disciplines.
    create_table :card_disciplines do |t|
      t.references :card, null: false, index: false, foreign_key: { on_delete: :cascade }
      t.references :discipline, null: false, foreign_key: true
      t.string :level, null: false
      t.timestamps
      t.index [ :card_id, :discipline_id ], unique: true
      t.check_constraint "level::text = ANY (ARRAY['inferior'::text, 'superior'::text])", name: "card_disciplines_level"
    end

    # Library requirements (AD-003): rows of one group are required together;
    # distinct groups are alternatives.
    create_table :card_discipline_requirements do |t|
      t.references :card, null: false, index: false, foreign_key: { on_delete: :cascade }
      t.references :discipline, null: false, foreign_key: true
      t.integer :group, null: false
      t.timestamps
      t.index [ :card_id, :discipline_id, :group ], unique: true
    end
  end
end
