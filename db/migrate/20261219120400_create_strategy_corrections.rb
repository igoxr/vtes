class CreateStrategyCorrections < ActiveRecord::Migration[8.1]
  def change
    # Keyed by the TWDA external ID without a foreign key, so a correction
    # survives the importer pruning the deck (STRAT-12). A NULL strategy is an
    # explicit correction to "Sem estratégia definida".
    create_table :twda_strategy_corrections do |t|
      t.string :external_id, null: false
      t.references :strategy, foreign_key: { on_delete: :restrict }
      t.bigint :actor_id, null: false
      t.timestamps
      t.index :external_id, unique: true
    end

    # Strategy values are keys (immutable); NULL is "Sem estratégia definida".
    # The actor has no foreign key: the ID outlives the account.
    create_table :strategy_correction_audits do |t|
      t.bigint :actor_id, null: false
      t.string :twda_external_id
      t.references :deck, index: false, foreign_key: { on_delete: :cascade }
      t.string :action, null: false
      t.string :prior_automatic
      t.string :prior_effective
      t.string :resulting_effective
      t.datetime :created_at, null: false
      t.index %i[twda_external_id created_at]
      t.index %i[deck_id created_at]
      t.check_constraint "(twda_external_id IS NULL) <> (deck_id IS NULL)", name: "strategy_correction_audits_subject"
      t.check_constraint "action IN ('create', 'update', 'remove')", name: "strategy_correction_audits_action"
    end
  end
end
