class AddPrioritizeStyleToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :prioritize_style, :boolean, null: false, default: true
  end
end
