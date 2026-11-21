class AddUsernameAndConfirmationToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :username, :string, null: false
    add_column :users, :confirmed_at, :datetime

    remove_index :users, :email_address, unique: true
    add_index :users, "lower(email_address)", unique: true, name: "index_users_on_lower_email_address"
    add_index :users, :username, unique: true
  end
end
