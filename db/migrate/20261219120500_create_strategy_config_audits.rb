class CreateStrategyConfigAudits < ActiveRecord::Migration[8.1]
  def change
    # actor_id without a foreign key: the actor's ID survives the account.
    create_table :strategy_config_audits do |t|
      t.bigint :actor_id, null: false
      t.string :subject_type, null: false
      t.bigint :subject_id, null: false
      t.string :operation, null: false
      t.datetime :created_at, null: false
      t.index %i[subject_type subject_id created_at], name: "index_strategy_config_audits_on_subject"
      t.check_constraint "operation IN ('create', 'update', 'deactivate')", name: "strategy_config_audits_operation"
    end

    create_table :strategy_config_audit_changes do |t|
      t.references :config_audit, null: false, foreign_key: { to_table: :strategy_config_audits, on_delete: :cascade }
      t.string :field, null: false
      t.text :before_value
      t.text :after_value
    end
  end
end
