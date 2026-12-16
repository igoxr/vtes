class CreateRoles < ActiveRecord::Migration[8.1]
  def change
    create_table :roles do |t|
      t.string :name, null: false
      t.timestamps
      t.index :name, unique: true
      t.check_constraint "name IN ('admin', 'moderator')", name: "roles_name"
    end
  end
end
