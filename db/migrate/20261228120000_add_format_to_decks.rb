class AddFormatToDecks < ActiveRecord::Migration[8.1]
  def change
    add_reference :decks, :format, foreign_key: { on_delete: :restrict }
  end
end
