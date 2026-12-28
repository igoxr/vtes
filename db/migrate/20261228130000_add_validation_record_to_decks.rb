class AddValidationRecordToDecks < ActiveRecord::Migration[8.1]
  def change
    add_reference :decks, :validated_ruleset, foreign_key: { to_table: :rulesets, on_delete: :restrict }
    add_reference :decks, :validated_banlist, foreign_key: { to_table: :banlists, on_delete: :restrict }
    add_column :decks, :validated_at, :datetime
  end
end
