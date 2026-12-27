# Rulings and translations from the KRCG vtes.json, with history (SRC-07, SRC-03, SRC-16).
# No cascade: a card never takes them with it.
class CreateCardRulingsAndTranslations < ActiveRecord::Migration[8.1]
  def change
    create_table :card_rulings do |t|
      t.references :card, null: false, foreign_key: true, index: false
      t.references :source, null: false, foreign_key: true
      t.string :external_id, null: false
      t.string :content_hash, null: false
      t.datetime :collected_at, null: false
      t.string :language, null: false
      t.integer :version, null: false
      t.string :group_name
      t.text :text, null: false
      t.boolean :current, null: false
      t.index %i[card_id content_hash], unique: true, where: "current", name: "index_card_rulings_on_current_content"
    end

    create_table :card_ruling_references do |t|
      t.references :card_ruling, null: false, foreign_key: true, index: false
      t.string :label, null: false
      t.string :url, null: false
      t.integer :position, null: false
      t.index %i[card_ruling_id position], unique: true
    end

    create_table :card_translations do |t|
      t.references :card, null: false, foreign_key: true, index: false
      t.references :source, null: false, foreign_key: true
      t.string :external_id, null: false
      t.string :content_hash, null: false
      t.datetime :collected_at, null: false
      t.string :language, null: false
      t.integer :version, null: false
      t.string :name, null: false
      t.text :text, null: false
      t.text :flavor_text
      t.boolean :current, null: false
      t.index %i[card_id language version], unique: true
      t.index %i[card_id language], unique: true, where: "current", name: "index_card_translations_on_current_language"
    end
  end
end
