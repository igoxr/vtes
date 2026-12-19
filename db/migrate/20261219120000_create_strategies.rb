class CreateStrategies < ActiveRecord::Migration[8.1]
  def change
    create_table :strategies do |t|
      t.string :key, null: false
      t.string :name, null: false
      t.string :kind, null: false
      t.boolean :active, null: false, default: true
      t.integer :min_points
      t.decimal :ratio_threshold, precision: 5, scale: 4
      t.integer :tie_break_position
      t.timestamps
      t.index :key, unique: true
      t.index :name, unique: true
      t.index :tie_break_position, unique: true
      t.index :kind, unique: true, where: "kind = 'toolbox'", name: "index_strategies_single_toolbox"
      t.check_constraint "key ~ '^[a-z][a-z0-9_]*$'", name: "strategies_key_format"
      t.check_constraint "kind IN ('score', 'toolbox', 'combo')", name: "strategies_kind"
      t.check_constraint "min_points >= 0", name: "strategies_min_points"
      t.check_constraint "ratio_threshold >= 0 AND ratio_threshold <= 1", name: "strategies_ratio_threshold"
      t.check_constraint "(kind = 'score') = (min_points IS NOT NULL AND ratio_threshold IS NOT NULL AND tie_break_position IS NOT NULL)",
                         name: "strategies_score_parameters"
    end

    create_table :strategy_signals do |t|
      t.references :strategy, null: false, foreign_key: { on_delete: :cascade }
      t.string :source, null: false
      t.string :pattern, null: false
      t.integer :weight, null: false
      t.timestamps
      t.check_constraint "source IN ('text', 'type')", name: "strategy_signals_source"
      t.check_constraint "weight >= 0", name: "strategy_signals_weight"
    end

    create_table :strategy_settings do |t|
      t.decimal :min_coverage, precision: 5, scale: 4, null: false
      t.decimal :toolbox_margin, precision: 5, scale: 4, null: false
      t.timestamps
      t.check_constraint "id = 1", name: "strategy_settings_single_row"
      t.check_constraint "min_coverage >= 0 AND min_coverage <= 1", name: "strategy_settings_min_coverage"
      t.check_constraint "toolbox_margin >= 0 AND toolbox_margin <= 1", name: "strategy_settings_toolbox_margin"
    end
  end
end
