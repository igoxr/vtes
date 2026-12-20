# A user deck's strategy category (STRAT-25, STRAT-27, STRAT-32). Existing
# decks start "pending": none is classified until its next line write or the
# owner's action.
class AddStrategyToDecks < ActiveRecord::Migration[8.1]
  def change
    change_table :decks, bulk: true do |t|
      t.references :auto_strategy, foreign_key: { to_table: :strategies, on_delete: :restrict }
      t.string :strategy_state, null: false, default: "pending"
      t.boolean :strategy_corrected, null: false, default: false
      t.references :corrected_strategy, foreign_key: { to_table: :strategies, on_delete: :restrict }
      t.check_constraint "strategy_state IN ('pending', 'classified', 'ineligible')", name: "decks_strategy_state"
      t.check_constraint "strategy_corrected OR corrected_strategy_id IS NULL", name: "decks_strategy_correction"
    end
  end
end
