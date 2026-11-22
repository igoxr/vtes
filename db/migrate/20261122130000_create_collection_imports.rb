class CreateCollectionImports < ActiveRecord::Migration[8.1]
  def change
    # The user's single in-flight import: a pending preview or the report of the
    # last applied one (COL-12, COL-13).
    create_table :collection_imports do |t|
      t.references :user, null: false, index: { unique: true }, foreign_key: { on_delete: :cascade }
      t.string :status, null: false
      t.string :filename
      t.text :warnings_text, null: false, default: ""
      t.timestamps
    end

    add_check_constraint :collection_imports, "status IN ('pending', 'applied')", name: "collection_imports_status"

    # Raw, stripped values of each data row. The printing FK nullifies so an
    # abandoned preview never blocks a catalog import; apply! treats a valid row
    # without printing as a stale preview. error_keys is space-separated, '' = importable.
    create_table :collection_import_rows do |t|
      t.references :collection_import, null: false, index: false, foreign_key: { on_delete: :cascade }
      t.integer :line, null: false
      t.string :set_abbrev, null: false, default: ""
      t.string :card_name, null: false, default: ""
      t.string :quantity, null: false, default: ""
      t.string :condition, null: false, default: ""
      t.string :language, null: false, default: ""
      t.string :card_id, null: false, default: ""
      t.references :printing, null: true, foreign_key: { on_delete: :nullify }
      t.string :error_keys, null: false, default: ""
      t.index [ :collection_import_id, :line ], unique: true
    end
  end
end
