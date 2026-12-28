class CreateBanlists < ActiveRecord::Migration[8.1]
  def up
    create_table :banlists do |t|
      t.integer :version, null: false, index: { unique: true }
      t.date :effective_on, null: false
      t.string :source_url
      t.boolean :current, null: false, default: false
      t.index :current, unique: true, where: "current"
      t.timestamps
    end

    create_table :banlist_entries do |t|
      t.references :banlist, null: false, foreign_key: true, index: false
      t.references :card, null: false, foreign_key: { on_delete: :restrict }, type: :bigint
      t.integer :banned_year, null: false
      t.integer :lifted_year
      t.index %i[banlist_id card_id banned_year], unique: true
      t.timestamps
    end

    [ Banlist, Banlist::Entry ].each(&:reset_column_information)
    years = select_rows("SELECT id, banned FROM cards WHERE banned IS NOT NULL").to_h { |id, year| [ id, Integer(year, 10) ] }
    Banlist::Backfill.call(years, source_url: Source::REGISTRY.fetch("vekn_cards").fetch(:url))
  end

  def down
    drop_table :banlist_entries
    drop_table :banlists
  end
end
