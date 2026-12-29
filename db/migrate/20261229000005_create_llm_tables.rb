class CreateLlmTables < ActiveRecord::Migration[8.1]
  def change
    create_table :llm_providers do |t|
      t.string :name, null: false
      t.string :slug, null: false, index: { unique: true }
      t.string :adapter_key, null: false
      t.string :api_base_url
      t.boolean :active, null: false, default: true
      t.boolean :default, null: false, default: false
      t.timestamps
    end
    add_check_constraint :llm_providers, "adapter_key::text = ANY (ARRAY['ollama'::text, 'openai'::text, 'openai_compatible'::text, 'anthropic'::text])",
                         name: "llm_providers_adapter_key"

    create_table :llm_models do |t|
      t.references :llm_provider, null: false, foreign_key: true, index: false
      t.string :name, null: false
      t.string :slug, null: false
      t.integer :context_window, null: false
      t.decimal :input_price_per_mtok, precision: 12, scale: 6, null: false, default: 0
      t.decimal :output_price_per_mtok, precision: 12, scale: 6, null: false, default: 0
      t.boolean :active, null: false, default: true
      t.timestamps
      t.index %i[llm_provider_id slug], unique: true
    end

    create_table :user_llm_credentials do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.references :llm_model, null: false, foreign_key: true
      t.text :api_key, null: false
      t.string :key_last4, null: false
      t.boolean :active, null: false, default: true
      t.datetime :validated_at, null: false
      t.string :last_error
      t.timestamps
    end
  end
end
