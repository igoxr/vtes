class CreateFormatsAndRulesets < ActiveRecord::Migration[8.1]
  def up
    create_table :formats do |t|
      t.string :slug, null: false, index: { unique: true }
      t.string :name, null: false
      t.boolean :default_format, null: false, default: false
      t.index :default_format, unique: true, where: "default_format"
      t.timestamps
    end

    create_table :rulesets do |t|
      t.references :format, null: false, foreign_key: true, index: false
      t.integer :version, null: false
      t.date :effective_on, null: false
      t.string :source_url
      t.integer :crypt_min, null: false
      t.integer :library_min, null: false
      t.integer :library_max, null: false
      # Consecutive crypt groups allowed; null means no limit.
      t.integer :crypt_group_span
      t.boolean :current, null: false, default: false
      t.index %i[format_id version], unique: true
      t.index :format_id, unique: true, where: "current", name: "index_rulesets_on_current_format_id"
      t.timestamps
    end

    [ Format, Format::Ruleset ].each(&:reset_column_information)
    Format::RulesetLoader.call(reclassify: false)
  end

  def down
    drop_table :rulesets
    drop_table :formats
  end
end
