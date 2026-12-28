class AddRetiredToSources < ActiveRecord::Migration[8.1]
  # A retired source stays indexed and is left out of every search (ING-10).
  def change
    add_column :sources, :retired, :boolean, null: false, default: false
  end
end
