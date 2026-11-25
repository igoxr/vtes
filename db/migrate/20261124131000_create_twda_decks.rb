class CreateTwdaDecks < ActiveRecord::Migration[8.1]
  def change
    # name may be "" (D1: 670 real decks have no title). The four score columns
    # are all NULL or all filled. Archetype columns are textual snapshots with no
    # FK to the catalog, so a catalog prune is never blocked by them.
    create_table :twda_decks do |t|
      t.string :external_id, null: false
      t.references :twda_event, null: false, foreign_key: { to_table: :twda_events, on_delete: :restrict }
      t.string :name, null: false
      t.string :player
      t.string :author
      t.text :comment
      t.integer :raven
      t.integer :score_round_gw
      t.decimal :score_round_vp, precision: 6, scale: 1
      t.decimal :score_finals_vp, precision: 6, scale: 1
      t.boolean :score_win
      t.string :archetype_clan
      t.string :archetype_label
      t.timestamps
      t.index :external_id, unique: true
      t.index :archetype_clan
      t.index :archetype_label
    end

    add_check_constraint :twda_decks,
      "(score_round_gw IS NULL AND score_round_vp IS NULL AND score_finals_vp IS NULL AND score_win IS NULL) OR " \
      "(score_round_gw IS NOT NULL AND score_round_vp IS NOT NULL AND score_finals_vp IS NOT NULL AND score_win IS NOT NULL)",
      name: "twda_decks_score_all_or_none"

    create_table :twda_archetype_disciplines do |t|
      t.references :twda_deck, null: false, index: false, foreign_key: { to_table: :twda_decks, on_delete: :cascade }
      t.string :discipline_abbrev, null: false
      t.timestamps
      t.index [ :twda_deck_id, :discipline_abbrev ], unique: true, name: "index_twda_archetype_disciplines_on_deck_and_abbrev"
      t.index :discipline_abbrev
    end
  end
end
