class CreateAssistantAttachments < ActiveRecord::Migration[8.1]
  def change
    create_table :assistant_attachments do |t|
      t.references :conversation, null: false, foreign_key: { to_table: :assistant_conversations, on_delete: :cascade }
      t.references :question, null: false, index: { unique: true }, foreign_key: { to_table: :assistant_questions, on_delete: :cascade }
      t.references :user, null: false, foreign_key: { on_delete: :cascade }
      t.string :filename, null: false
      t.integer :byte_size, null: false
      t.text :content, null: false
      t.datetime :created_at, null: false
    end
  end
end
