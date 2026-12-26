class CreateSourceProvenance < ActiveRecord::Migration[8.1]
  def change
    create_table :sources do |t|
      t.string :slug, null: false
      t.string :name, null: false
      t.string :url, null: false
      t.string :source_type, null: false
      t.string :reliability_level, null: false
      t.string :license, null: false
      t.text :attribution, null: false
      t.timestamps
      t.index :slug, unique: true
      t.check_constraint "reliability_level IN ('L1', 'L2', 'L3', 'L4', 'L5')", name: "sources_reliability_level"
    end

    # Every published text of a card; no cascade, so a card never takes its history with it.
    create_table :card_versions do |t|
      t.references :card, null: false, foreign_key: true, index: false
      t.references :source, null: false, foreign_key: true
      t.string :external_id, null: false
      t.string :content_hash, null: false
      t.datetime :collected_at, null: false
      t.string :language, null: false
      t.integer :version, null: false
      t.string :name, null: false
      t.string :aka
      t.string :card_type, null: false
      t.text :text, null: false
      t.text :flavor_text
      t.boolean :current, null: false
      t.index %i[card_id version], unique: true
      t.index :card_id, unique: true, where: "current", name: "index_card_versions_on_current_card_id"
    end

    # Nullable: rows imported before provenance get it on the next import.
    %i[printings twda_decks].each do |table|
      add_reference table, :source, foreign_key: true
      add_column table, :content_hash, :string
      add_column table, :collected_at, :datetime
      add_column table, :language, :string
      add_column table, :version, :integer
    end
    add_column :printings, :external_id, :string
  end
end
