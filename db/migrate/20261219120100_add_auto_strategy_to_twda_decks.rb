class AddAutoStrategyToTwdaDecks < ActiveRecord::Migration[8.1]
  def change
    add_reference :twda_decks, :auto_strategy, foreign_key: { to_table: :strategies, on_delete: :restrict }
  end
end
