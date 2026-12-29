class CreateAssistantTables < ActiveRecord::Migration[8.1]
  def change
    create_table :assistant_conversations do |t|
      t.references :user, null: false, foreign_key: true
      t.references :deck, foreign_key: { on_delete: :nullify }
      # Stays true after the deck is deleted, so the page can say so (AST-10).
      t.boolean :with_deck, null: false, default: false
      t.string :title, null: false
      t.timestamps
    end

    create_table :assistant_questions do |t|
      t.references :conversation, null: false, foreign_key: { to_table: :assistant_conversations, on_delete: :cascade }
      t.references :user, null: false, foreign_key: true
      t.text :content, null: false
      t.string :status, null: false, default: "pending"
      t.string :error_kind
      t.date :day, null: false
      t.datetime :started_at
      t.datetime :finished_at
      t.string :intent
      t.text :search_query
      t.jsonb :answer
      t.jsonb :retrieved, null: false, default: []
      t.jsonb :proposal
      t.datetime :applied_at
      t.string :provider
      t.string :model
      t.bigint :credential_id
      t.string :prompt_version
      t.integer :input_tokens
      t.integer :output_tokens
      t.decimal :estimated_cost, precision: 12, scale: 6
      t.integer :retrieval_ms
      t.integer :generation_ms
      t.timestamps

      t.index :user_id, unique: true, where: "status = 'pending'", name: "index_assistant_questions_one_pending"
      t.index :created_at
      t.check_constraint "status::text = ANY (ARRAY['pending'::character varying, 'completed'::character varying, " \
                         "'failed'::character varying]::text[])", name: "assistant_questions_status"
    end

    create_table :assistant_daily_usages do |t|
      t.references :user, null: false, foreign_key: { on_delete: :cascade }, index: false
      t.date :day, null: false
      t.integer :count, null: false, default: 0
      t.index [ :user_id, :day ], unique: true
    end
  end
end
