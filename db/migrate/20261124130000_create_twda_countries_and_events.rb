class CreateTwdaCountriesAndEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :twda_countries do |t|
      t.string :code, null: false
      t.string :name, null: false
      t.string :continent
      t.string :flag
      t.timestamps
      t.index :code, unique: true
    end

    # AD-013: identity_key is the normalized (url, name, date, place, country)
    # composite, computed in Ruby; a UNIQUE over nullable columns would not
    # deduplicate on PostgreSQL 14.
    create_table :twda_events do |t|
      t.text :identity_key, null: false
      t.string :name, null: false
      t.date :date, null: false
      t.date :end_date
      t.string :place
      t.string :format
      t.string :url
      t.boolean :online
      t.boolean :finals
      t.integer :players_count
      t.integer :rounds
      t.references :country, foreign_key: { to_table: :twda_countries, on_delete: :restrict }
      t.timestamps
      t.index :identity_key, unique: true
      t.index :date
    end

    add_check_constraint :twda_events, "players_count >= 0", name: "twda_events_players_count"
    add_check_constraint :twda_events, "rounds >= 0", name: "twda_events_rounds"
  end
end
