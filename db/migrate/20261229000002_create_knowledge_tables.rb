class CreateKnowledgeTables < ActiveRecord::Migration[8.1]
  def change
    create_table :knowledge_chunks do |t|
      t.references :source, null: false, foreign_key: true
      t.string :kind, null: false
      t.string :reference, null: false
      t.string :document_key
      t.string :title, null: false
      t.string :section
      t.string :language, null: false
      t.string :document_version
      t.datetime :collected_at, null: false
      t.text :content, null: false
      t.string :content_hash, null: false
      t.integer :version, null: false, default: 1
      t.boolean :current, null: false, default: false
      t.boolean :pending, null: false, default: false
      # No fixed dimension: it follows the configured model, and the search is exact (AD-072).
      t.vector :embedding, null: false
      t.string :embedding_model, null: false
      t.integer :embedding_dimensions, null: false
      t.jsonb :metadata, null: false, default: {}
      t.virtual :search, type: :tsvector, stored: true,
                         as: "to_tsvector('english'::regconfig, (((title)::text || ' '::text) || content))"
      t.timestamps

      t.index :reference, unique: true, where: "current", name: "index_knowledge_chunks_current_reference"
      t.index [ :kind, :document_key ]
      t.index :search, using: :gin
      t.check_constraint "kind::text = ANY (ARRAY['document'::character varying, 'card'::character varying, " \
                         "'ruling'::character varying, 'twda_deck'::character varying]::text[])", name: "knowledge_chunks_kind"
    end

    create_table :knowledge_submissions do |t|
      t.references :import_run, null: false, foreign_key: true, index: { unique: true }
      t.string :document_key, null: false
      t.text :content, null: false, default: ""
      t.timestamps

      t.index :document_key, unique: true
    end
  end
end
