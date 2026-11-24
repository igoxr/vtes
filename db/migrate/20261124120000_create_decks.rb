class CreateDecks < ActiveRecord::Migration[8.1]
  def change
    # DKB-06: decks are private by default. The name is written into the text
    # export header, so the model also rejects line breaks.
    create_table :decks do |t|
      t.references :user, null: false, index: false, foreign_key: { on_delete: :cascade }
      t.string :name, null: false
      t.boolean :public, null: false, default: false
      t.timestamps
      t.index [ :user_id, :updated_at ]
    end

    add_check_constraint :decks, "char_length(name) BETWEEN 1 AND 100", name: "decks_name_length"
  end
end
