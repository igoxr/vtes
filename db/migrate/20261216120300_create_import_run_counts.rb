class CreateImportRunCounts < ActiveRecord::Migration[8.1]
  def change
    create_table :import_run_counts do |t|
      t.references :import_run, null: false, foreign_key: { on_delete: :cascade }, index: false
      t.string :name, null: false
      t.integer :value, null: false
      t.index %i[import_run_id name], unique: true
      t.check_constraint "value >= 0", name: "import_run_counts_value"
    end
  end
end
