# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_31_000000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "unaccent"
  enable_extension "vector"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "artists", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_artists_on_name", unique: true
  end

  create_table "assistant_attachments", force: :cascade do |t|
    t.bigint "conversation_id", null: false
    t.bigint "question_id", null: false
    t.bigint "user_id", null: false
    t.string "filename", null: false
    t.integer "byte_size", null: false
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.index ["conversation_id"], name: "index_assistant_attachments_on_conversation_id"
    t.index ["question_id"], name: "index_assistant_attachments_on_question_id", unique: true
    t.index ["user_id"], name: "index_assistant_attachments_on_user_id"
  end

  create_table "assistant_conversations", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "deck_id"
    t.boolean "with_deck", default: false, null: false
    t.string "title", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["deck_id"], name: "index_assistant_conversations_on_deck_id"
    t.index ["user_id"], name: "index_assistant_conversations_on_user_id"
  end

  create_table "assistant_daily_usages", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.date "day", null: false
    t.integer "count", default: 0, null: false
    t.index ["user_id", "day"], name: "index_assistant_daily_usages_on_user_id_and_day", unique: true
  end

  create_table "assistant_questions", force: :cascade do |t|
    t.bigint "conversation_id", null: false
    t.bigint "user_id", null: false
    t.text "content", null: false
    t.string "status", default: "pending", null: false
    t.string "error_kind"
    t.date "day", null: false
    t.datetime "started_at"
    t.datetime "finished_at"
    t.string "intent"
    t.text "search_query"
    t.jsonb "answer"
    t.jsonb "retrieved", default: [], null: false
    t.jsonb "proposal"
    t.datetime "applied_at"
    t.string "provider"
    t.string "model"
    t.bigint "credential_id"
    t.string "prompt_version"
    t.integer "input_tokens"
    t.integer "output_tokens"
    t.decimal "estimated_cost", precision: 12, scale: 6
    t.integer "retrieval_ms"
    t.integer "generation_ms"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "diagnostic"
    t.index ["conversation_id"], name: "index_assistant_questions_on_conversation_id"
    t.index ["created_at"], name: "index_assistant_questions_on_created_at"
    t.index ["user_id"], name: "index_assistant_questions_on_user_id"
    t.index ["user_id"], name: "index_assistant_questions_one_pending", unique: true, where: "((status)::text = 'pending'::text)"
    t.check_constraint "status::text = ANY (ARRAY['pending'::character varying::text, 'completed'::character varying::text, 'failed'::character varying::text])", name: "assistant_questions_status"
  end

  create_table "banlist_entries", force: :cascade do |t|
    t.bigint "banlist_id", null: false
    t.bigint "card_id", null: false
    t.integer "banned_year", null: false
    t.integer "lifted_year"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["banlist_id", "card_id", "banned_year"], name: "idx_on_banlist_id_card_id_banned_year_4dbbd84feb", unique: true
    t.index ["card_id"], name: "index_banlist_entries_on_card_id"
  end

  create_table "banlists", force: :cascade do |t|
    t.integer "version", null: false
    t.date "effective_on", null: false
    t.string "source_url"
    t.boolean "current", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["current"], name: "index_banlists_on_current", unique: true, where: "current"
    t.index ["version"], name: "index_banlists_on_version", unique: true
  end

  create_table "card_artists", force: :cascade do |t|
    t.bigint "card_id", null: false
    t.bigint "artist_id", null: false
    t.integer "position", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["artist_id"], name: "index_card_artists_on_artist_id"
    t.index ["card_id", "artist_id"], name: "index_card_artists_on_card_id_and_artist_id", unique: true
  end

  create_table "card_attributes", force: :cascade do |t|
    t.bigint "card_id", null: false
    t.string "category", null: false
    t.string "value", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["card_id", "category", "value"], name: "index_card_attributes_on_card_id_and_category_and_value", unique: true
    t.index ["category", "value"], name: "index_card_attributes_on_category_and_value"
    t.check_constraint "category::text = ANY (ARRAY['sect'::text, 'title'::text, 'trait'::text])", name: "card_attributes_category"
  end

  create_table "card_card_types", force: :cascade do |t|
    t.bigint "card_id", null: false
    t.bigint "card_type_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["card_id", "card_type_id"], name: "index_card_card_types_on_card_id_and_card_type_id", unique: true
    t.index ["card_type_id"], name: "index_card_card_types_on_card_type_id"
  end

  create_table "card_clans", force: :cascade do |t|
    t.bigint "card_id", null: false
    t.bigint "clan_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["card_id", "clan_id"], name: "index_card_clans_on_card_id_and_clan_id", unique: true
    t.index ["clan_id"], name: "index_card_clans_on_clan_id"
  end

  create_table "card_discipline_requirements", force: :cascade do |t|
    t.bigint "card_id", null: false
    t.bigint "discipline_id", null: false
    t.integer "group", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["card_id", "discipline_id", "group"], name: "idx_on_card_id_discipline_id_group_acf64d933f", unique: true
    t.index ["discipline_id"], name: "index_card_discipline_requirements_on_discipline_id"
  end

  create_table "card_disciplines", force: :cascade do |t|
    t.bigint "card_id", null: false
    t.bigint "discipline_id", null: false
    t.string "level", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["card_id", "discipline_id"], name: "index_card_disciplines_on_card_id_and_discipline_id", unique: true
    t.index ["discipline_id"], name: "index_card_disciplines_on_discipline_id"
    t.check_constraint "level::text = ANY (ARRAY['inferior'::text, 'superior'::text])", name: "card_disciplines_level"
  end

  create_table "card_ruling_references", force: :cascade do |t|
    t.bigint "card_ruling_id", null: false
    t.string "label", null: false
    t.string "url", null: false
    t.integer "position", null: false
    t.index ["card_ruling_id", "position"], name: "index_card_ruling_references_on_card_ruling_id_and_position", unique: true
  end

  create_table "card_rulings", force: :cascade do |t|
    t.bigint "card_id", null: false
    t.bigint "source_id", null: false
    t.string "external_id", null: false
    t.string "content_hash", null: false
    t.datetime "collected_at", null: false
    t.string "language", null: false
    t.integer "version", null: false
    t.string "group_name"
    t.text "text", null: false
    t.boolean "current", null: false
    t.index ["card_id", "content_hash"], name: "index_card_rulings_on_current_content", unique: true, where: "current"
    t.index ["source_id"], name: "index_card_rulings_on_source_id"
  end

  create_table "card_sets", force: :cascade do |t|
    t.integer "vekn_id"
    t.string "abbrev", null: false
    t.string "full_name"
    t.date "release_date"
    t.string "company"
    t.boolean "derived", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["abbrev"], name: "index_card_sets_on_abbrev", unique: true
    t.index ["vekn_id"], name: "index_card_sets_on_vekn_id", unique: true, where: "(vekn_id IS NOT NULL)"
  end

  create_table "card_translations", force: :cascade do |t|
    t.bigint "card_id", null: false
    t.bigint "source_id", null: false
    t.string "external_id", null: false
    t.string "content_hash", null: false
    t.datetime "collected_at", null: false
    t.string "language", null: false
    t.integer "version", null: false
    t.string "name", null: false
    t.text "text", null: false
    t.text "flavor_text"
    t.boolean "current", null: false
    t.index ["card_id", "language", "version"], name: "index_card_translations_on_card_id_and_language_and_version", unique: true
    t.index ["card_id", "language"], name: "index_card_translations_on_current_language", unique: true, where: "current"
    t.index ["source_id"], name: "index_card_translations_on_source_id"
  end

  create_table "card_types", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_card_types_on_name", unique: true
  end

  create_table "card_versions", force: :cascade do |t|
    t.bigint "card_id", null: false
    t.bigint "source_id", null: false
    t.string "external_id", null: false
    t.string "content_hash", null: false
    t.datetime "collected_at", null: false
    t.string "language", null: false
    t.integer "version", null: false
    t.string "name", null: false
    t.string "aka"
    t.string "card_type", null: false
    t.text "text", null: false
    t.text "flavor_text"
    t.boolean "current", null: false
    t.index ["card_id", "version"], name: "index_card_versions_on_card_id_and_version", unique: true
    t.index ["card_id"], name: "index_card_versions_on_current_card_id", unique: true, where: "current"
    t.index ["source_id"], name: "index_card_versions_on_source_id"
  end

  create_table "cards", id: :bigint, default: nil, force: :cascade do |t|
    t.string "kind", null: false
    t.string "name", null: false
    t.string "aka"
    t.string "card_type", null: false
    t.text "text", default: "", null: false
    t.text "flavor_text"
    t.string "name_search", default: "", null: false
    t.text "text_search", default: "", null: false
    t.string "path"
    t.integer "capacity"
    t.string "crypt_group"
    t.boolean "advanced", default: false, null: false
    t.string "pool_cost"
    t.string "blood_cost"
    t.string "conviction_cost"
    t.boolean "burn_option", default: false, null: false
    t.string "requirement"
    t.string "library_capacity"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "retired_at"
    t.index ["kind", "name_search"], name: "index_cards_on_kind_and_name_search"
    t.check_constraint "kind::text = 'crypt'::text AND pool_cost IS NULL AND blood_cost IS NULL AND conviction_cost IS NULL OR kind::text = 'library'::text AND capacity IS NULL AND crypt_group IS NULL", name: "cards_kind_columns"
    t.check_constraint "kind::text = ANY (ARRAY['crypt'::text, 'library'::text])", name: "cards_kind"
  end

  create_table "clans", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_clans_on_name", unique: true
  end

  create_table "collection_import_rows", force: :cascade do |t|
    t.bigint "collection_import_id", null: false
    t.integer "line", null: false
    t.string "set_abbrev", default: "", null: false
    t.string "card_name", default: "", null: false
    t.string "quantity", default: "", null: false
    t.string "condition", default: "", null: false
    t.string "language", default: "", null: false
    t.string "card_id", default: "", null: false
    t.bigint "printing_id"
    t.string "error_keys", default: "", null: false
    t.index ["collection_import_id", "line"], name: "index_collection_import_rows_on_collection_import_id_and_line", unique: true
    t.index ["printing_id"], name: "index_collection_import_rows_on_printing_id"
  end

  create_table "collection_imports", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "status", null: false
    t.string "filename"
    t.text "warnings_text", default: "", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_collection_imports_on_user_id", unique: true
    t.check_constraint "status::text = ANY (ARRAY['pending'::character varying::text, 'applied'::character varying::text])", name: "collection_imports_status"
  end

  create_table "collection_items", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "printing_id", null: false
    t.integer "quantity", null: false
    t.string "condition", default: "", null: false
    t.string "language", default: "", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["printing_id"], name: "index_collection_items_on_printing_id"
    t.index ["user_id", "printing_id", "condition", "language"], name: "index_collection_items_on_key", unique: true
    t.check_constraint "condition::text = ANY (ARRAY[''::character varying::text, 'near_mint'::character varying::text, 'lightly_played'::character varying::text, 'moderately_played'::character varying::text, 'heavily_played'::character varying::text, 'damaged'::character varying::text])", name: "collection_items_condition"
    t.check_constraint "language::text = ANY (ARRAY[''::character varying::text, 'en'::character varying::text, 'pt'::character varying::text, 'es'::character varying::text, 'fr'::character varying::text, 'de'::character varying::text, 'it'::character varying::text])", name: "collection_items_language"
    t.check_constraint "quantity >= 1 AND quantity <= 9999", name: "collection_items_quantity"
  end

  create_table "deck_cards", force: :cascade do |t|
    t.bigint "deck_id", null: false
    t.bigint "card_id", null: false
    t.integer "quantity", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["card_id"], name: "index_deck_cards_on_card_id"
    t.index ["deck_id", "card_id"], name: "index_deck_cards_on_deck_id_and_card_id", unique: true
    t.check_constraint "quantity >= 1 AND quantity <= 999", name: "deck_cards_quantity"
  end

  create_table "deck_twda_origins", force: :cascade do |t|
    t.bigint "deck_id", null: false
    t.bigint "twda_deck_id"
    t.string "twda_external_id", null: false
    t.string "twda_name", null: false
    t.integer "unrecognized_cards", null: false
    t.integer "unrecognized_copies", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["deck_id"], name: "index_deck_twda_origins_on_deck_id", unique: true
    t.index ["twda_deck_id"], name: "index_deck_twda_origins_on_twda_deck_id"
    t.check_constraint "unrecognized_cards >= 0 AND unrecognized_copies >= unrecognized_cards", name: "deck_twda_origins_counts"
  end

  create_table "decks", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "name", null: false
    t.boolean "public", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "auto_strategy_id"
    t.string "strategy_state", default: "pending", null: false
    t.boolean "strategy_corrected", default: false, null: false
    t.bigint "corrected_strategy_id"
    t.bigint "format_id"
    t.bigint "validated_ruleset_id"
    t.bigint "validated_banlist_id"
    t.datetime "validated_at"
    t.index ["auto_strategy_id"], name: "index_decks_on_auto_strategy_id"
    t.index ["corrected_strategy_id"], name: "index_decks_on_corrected_strategy_id"
    t.index ["format_id"], name: "index_decks_on_format_id"
    t.index ["user_id", "updated_at"], name: "index_decks_on_user_id_and_updated_at"
    t.index ["validated_banlist_id"], name: "index_decks_on_validated_banlist_id"
    t.index ["validated_ruleset_id"], name: "index_decks_on_validated_ruleset_id"
    t.check_constraint "char_length(name::text) >= 1 AND char_length(name::text) <= 100", name: "decks_name_length"
    t.check_constraint "strategy_corrected OR corrected_strategy_id IS NULL", name: "decks_strategy_correction"
    t.check_constraint "strategy_state::text = ANY (ARRAY['pending'::character varying::text, 'classified'::character varying::text, 'ineligible'::character varying::text])", name: "decks_strategy_state"
  end

  create_table "disciplines", force: :cascade do |t|
    t.string "abbrev", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["abbrev"], name: "index_disciplines_on_abbrev", unique: true
    t.index ["name"], name: "index_disciplines_on_name", unique: true
  end

  create_table "formats", force: :cascade do |t|
    t.string "slug", null: false
    t.string "name", null: false
    t.boolean "default_format", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["default_format"], name: "index_formats_on_default_format", unique: true, where: "default_format"
    t.index ["slug"], name: "index_formats_on_slug", unique: true
  end

  create_table "import_run_counts", force: :cascade do |t|
    t.bigint "import_run_id", null: false
    t.string "name", null: false
    t.integer "value", null: false
    t.index ["import_run_id", "name"], name: "index_import_run_counts_on_import_run_id_and_name", unique: true
    t.check_constraint "value >= 0", name: "import_run_counts_value"
  end

  create_table "import_runs", force: :cascade do |t|
    t.bigint "user_id"
    t.string "status", default: "queued", null: false
    t.string "file_token"
    t.string "job_id"
    t.datetime "submitted_at", null: false
    t.datetime "started_at"
    t.datetime "finished_at"
    t.text "messages_text", default: "", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "source_id"
    t.string "trigger", default: "upload", null: false
    t.string "file_hash"
    t.index ["file_token"], name: "index_import_runs_on_file_token", unique: true
    t.index ["source_id"], name: "index_import_runs_on_source_id"
    t.index ["status"], name: "index_import_runs_on_status", where: "((status)::text = ANY (ARRAY[('queued'::character varying)::text, ('running'::character varying)::text]))"
    t.index ["submitted_at", "id"], name: "index_import_runs_on_submitted_at_and_id", order: :desc
    t.index ["user_id"], name: "index_import_runs_on_user_id"
    t.check_constraint "(status::text <> ALL (ARRAY['running'::character varying::text, 'succeeded'::character varying::text])) OR started_at IS NOT NULL", name: "import_runs_started"
    t.check_constraint "(status::text = ANY (ARRAY['succeeded'::character varying::text, 'failed'::character varying::text, 'skipped'::character varying::text])) = (finished_at IS NOT NULL)", name: "import_runs_finished"
    t.check_constraint "status::text = ANY (ARRAY['queued'::character varying::text, 'running'::character varying::text, 'succeeded'::character varying::text, 'failed'::character varying::text, 'skipped'::character varying::text])", name: "import_runs_status"
    t.check_constraint "trigger::text = ANY (ARRAY['upload'::character varying::text, 'cli'::character varying::text, 'scheduled'::character varying::text])", name: "import_runs_trigger"
  end

  create_table "knowledge_chunks", force: :cascade do |t|
    t.bigint "source_id", null: false
    t.string "kind", null: false
    t.string "reference", null: false
    t.string "document_key"
    t.string "title", null: false
    t.string "section"
    t.string "language", null: false
    t.string "document_version"
    t.datetime "collected_at", null: false
    t.text "content", null: false
    t.string "content_hash", null: false
    t.integer "version", default: 1, null: false
    t.boolean "current", default: false, null: false
    t.boolean "pending", default: false, null: false
    t.vector "embedding", null: false
    t.string "embedding_model", null: false
    t.integer "embedding_dimensions", null: false
    t.jsonb "metadata", default: {}, null: false
    t.virtual "search", type: :tsvector, as: "to_tsvector('english'::regconfig, (((title)::text || ' '::text) || content))", stored: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["kind", "document_key"], name: "index_knowledge_chunks_on_kind_and_document_key"
    t.index ["reference"], name: "index_knowledge_chunks_current_reference", unique: true, where: "current"
    t.index ["search"], name: "index_knowledge_chunks_on_search", using: :gin
    t.index ["source_id"], name: "index_knowledge_chunks_on_source_id"
    t.check_constraint "kind::text = ANY (ARRAY['document'::character varying::text, 'card'::character varying::text, 'ruling'::character varying::text, 'twda_deck'::character varying::text])", name: "knowledge_chunks_kind"
  end

  create_table "knowledge_submissions", force: :cascade do |t|
    t.bigint "import_run_id", null: false
    t.string "document_key", null: false
    t.text "content", default: "", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["document_key"], name: "index_knowledge_submissions_on_document_key", unique: true
    t.index ["import_run_id"], name: "index_knowledge_submissions_on_import_run_id", unique: true
  end

  create_table "llm_models", force: :cascade do |t|
    t.bigint "llm_provider_id", null: false
    t.string "name", null: false
    t.string "slug", null: false
    t.integer "context_window", null: false
    t.decimal "input_price_per_mtok", precision: 12, scale: 6, default: "0.0", null: false
    t.decimal "output_price_per_mtok", precision: 12, scale: 6, default: "0.0", null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["llm_provider_id", "slug"], name: "index_llm_models_on_llm_provider_id_and_slug", unique: true
  end

  create_table "llm_providers", force: :cascade do |t|
    t.string "name", null: false
    t.string "slug", null: false
    t.string "adapter_key", null: false
    t.string "api_base_url"
    t.boolean "active", default: true, null: false
    t.boolean "default", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["slug"], name: "index_llm_providers_on_slug", unique: true
    t.check_constraint "adapter_key::text = ANY (ARRAY['ollama'::text, 'openai'::text, 'openai_compatible'::text, 'anthropic'::text])", name: "llm_providers_adapter_key"
  end

  create_table "precon_cards", force: :cascade do |t|
    t.bigint "precon_id", null: false
    t.bigint "card_id", null: false
    t.integer "quantity", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["card_id"], name: "index_precon_cards_on_card_id"
    t.index ["precon_id", "card_id"], name: "index_precon_cards_on_precon_id_and_card_id", unique: true
  end

  create_table "precons", force: :cascade do |t|
    t.bigint "card_set_id", null: false
    t.string "code", null: false
    t.string "slug", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["card_set_id", "code"], name: "index_precons_on_card_set_id_and_code", unique: true
    t.index ["slug"], name: "index_precons_on_slug", unique: true
  end

  create_table "printing_segments", force: :cascade do |t|
    t.bigint "printing_id", null: false
    t.integer "position", null: false
    t.string "code", default: "", null: false
    t.string "quantity"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["printing_id", "position"], name: "index_printing_segments_on_printing_id_and_position", unique: true
  end

  create_table "printings", force: :cascade do |t|
    t.bigint "card_id", null: false
    t.bigint "card_set_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "source_id"
    t.string "content_hash"
    t.datetime "collected_at"
    t.string "language"
    t.integer "version"
    t.string "external_id"
    t.datetime "retired_at"
    t.index ["card_id", "card_set_id"], name: "index_printings_on_card_id_and_card_set_id", unique: true
    t.index ["card_set_id"], name: "index_printings_on_card_set_id"
    t.index ["source_id"], name: "index_printings_on_source_id"
  end

  create_table "roles", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_roles_on_name", unique: true
    t.check_constraint "name::text = ANY (ARRAY['admin'::character varying::text, 'moderator'::character varying::text])", name: "roles_name"
  end

  create_table "rulesets", force: :cascade do |t|
    t.bigint "format_id", null: false
    t.integer "version", null: false
    t.date "effective_on", null: false
    t.string "source_url"
    t.integer "crypt_min", null: false
    t.integer "library_min", null: false
    t.integer "library_max", null: false
    t.integer "crypt_group_span"
    t.boolean "current", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["format_id", "version"], name: "index_rulesets_on_format_id_and_version", unique: true
    t.index ["format_id"], name: "index_rulesets_on_current_format_id", unique: true, where: "current"
  end

  create_table "sessions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "sources", force: :cascade do |t|
    t.string "slug", null: false
    t.string "name", null: false
    t.string "url", null: false
    t.string "source_type", null: false
    t.string "reliability_level", null: false
    t.string "license", null: false
    t.text "attribution", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "retired", default: false, null: false
    t.index ["slug"], name: "index_sources_on_slug", unique: true
    t.check_constraint "reliability_level::text = ANY (ARRAY['L1'::character varying::text, 'L2'::character varying::text, 'L3'::character varying::text, 'L4'::character varying::text, 'L5'::character varying::text])", name: "sources_reliability_level"
  end

  create_table "strategies", force: :cascade do |t|
    t.string "key", null: false
    t.string "name", null: false
    t.string "kind", null: false
    t.boolean "active", default: true, null: false
    t.integer "min_points"
    t.decimal "ratio_threshold", precision: 5, scale: 4
    t.integer "tie_break_position"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_strategies_on_key", unique: true
    t.index ["kind"], name: "index_strategies_single_toolbox", unique: true, where: "((kind)::text = 'toolbox'::text)"
    t.index ["name"], name: "index_strategies_on_name", unique: true
    t.index ["tie_break_position"], name: "index_strategies_on_tie_break_position", unique: true
    t.check_constraint "(kind::text = 'score'::text) = (min_points IS NOT NULL AND ratio_threshold IS NOT NULL AND tie_break_position IS NOT NULL)", name: "strategies_score_parameters"
    t.check_constraint "key::text ~ '^[a-z][a-z0-9_]*$'::text", name: "strategies_key_format"
    t.check_constraint "kind::text = ANY (ARRAY['score'::character varying::text, 'toolbox'::character varying::text, 'combo'::character varying::text])", name: "strategies_kind"
    t.check_constraint "min_points >= 0", name: "strategies_min_points"
    t.check_constraint "ratio_threshold >= 0::numeric AND ratio_threshold <= 1::numeric", name: "strategies_ratio_threshold"
  end

  create_table "strategy_combo_signatures", force: :cascade do |t|
    t.bigint "strategy_id", null: false
    t.string "name", null: false
    t.boolean "active", default: true, null: false
    t.integer "position", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_strategy_combo_signatures_on_name", unique: true
    t.index ["strategy_id"], name: "index_strategy_combo_signatures_on_strategy_id"
  end

  create_table "strategy_config_audit_changes", force: :cascade do |t|
    t.bigint "config_audit_id", null: false
    t.string "field", null: false
    t.text "before_value"
    t.text "after_value"
    t.index ["config_audit_id"], name: "index_strategy_config_audit_changes_on_config_audit_id"
  end

  create_table "strategy_config_audits", force: :cascade do |t|
    t.bigint "actor_id", null: false
    t.string "subject_type", null: false
    t.bigint "subject_id", null: false
    t.string "operation", null: false
    t.datetime "created_at", null: false
    t.index ["subject_type", "subject_id", "created_at"], name: "index_strategy_config_audits_on_subject"
    t.check_constraint "operation::text = ANY (ARRAY['create'::character varying::text, 'update'::character varying::text, 'deactivate'::character varying::text])", name: "strategy_config_audits_operation"
  end

  create_table "strategy_correction_audits", force: :cascade do |t|
    t.bigint "actor_id", null: false
    t.string "twda_external_id"
    t.bigint "deck_id"
    t.string "action", null: false
    t.string "prior_automatic"
    t.string "prior_effective"
    t.string "resulting_effective"
    t.datetime "created_at", null: false
    t.index ["deck_id", "created_at"], name: "index_strategy_correction_audits_on_deck_id_and_created_at"
    t.index ["twda_external_id", "created_at"], name: "idx_on_twda_external_id_created_at_6f3d74a1c4"
    t.check_constraint "(twda_external_id IS NULL) <> (deck_id IS NULL)", name: "strategy_correction_audits_subject"
    t.check_constraint "action::text = ANY (ARRAY['create'::character varying::text, 'update'::character varying::text, 'remove'::character varying::text])", name: "strategy_correction_audits_action"
  end

  create_table "strategy_crypt_requirements", force: :cascade do |t|
    t.bigint "combo_signature_id", null: false
    t.string "kind", null: false
    t.string "value"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["combo_signature_id"], name: "index_strategy_crypt_requirements_on_combo_signature_id"
    t.check_constraint "(kind::text = 'any'::text) = (value IS NULL)", name: "strategy_crypt_requirements_value"
    t.check_constraint "kind::text = ANY (ARRAY['any'::character varying::text, 'card'::character varying::text, 'clan'::character varying::text, 'title'::character varying::text, 'discipline'::character varying::text])", name: "strategy_crypt_requirements_kind"
  end

  create_table "strategy_settings", force: :cascade do |t|
    t.decimal "min_coverage", precision: 5, scale: 4, null: false
    t.decimal "toolbox_margin", precision: 5, scale: 4, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.check_constraint "id = 1", name: "strategy_settings_single_row"
    t.check_constraint "min_coverage >= 0::numeric AND min_coverage <= 1::numeric", name: "strategy_settings_min_coverage"
    t.check_constraint "toolbox_margin >= 0::numeric AND toolbox_margin <= 1::numeric", name: "strategy_settings_toolbox_margin"
  end

  create_table "strategy_signals", force: :cascade do |t|
    t.bigint "strategy_id", null: false
    t.string "source", null: false
    t.string "pattern", null: false
    t.integer "weight", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["strategy_id"], name: "index_strategy_signals_on_strategy_id"
    t.check_constraint "source::text = ANY (ARRAY['text'::character varying::text, 'type'::character varying::text])", name: "strategy_signals_source"
    t.check_constraint "weight >= 0", name: "strategy_signals_weight"
  end

  create_table "strategy_signature_cards", force: :cascade do |t|
    t.bigint "combo_signature_id", null: false
    t.integer "card_id", null: false
    t.integer "min_quantity", null: false
    t.integer "alternative_group", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["combo_signature_id", "card_id"], name: "idx_on_combo_signature_id_card_id_686b8f875e", unique: true
    t.index ["combo_signature_id"], name: "index_strategy_signature_cards_on_combo_signature_id"
    t.check_constraint "min_quantity >= 1", name: "strategy_signature_cards_min_quantity"
  end

  create_table "twda_archetype_disciplines", force: :cascade do |t|
    t.bigint "twda_deck_id", null: false
    t.string "discipline_abbrev", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["discipline_abbrev"], name: "index_twda_archetype_disciplines_on_discipline_abbrev"
    t.index ["twda_deck_id", "discipline_abbrev"], name: "index_twda_archetype_disciplines_on_deck_and_abbrev", unique: true
  end

  create_table "twda_countries", force: :cascade do |t|
    t.string "code", null: false
    t.string "name", null: false
    t.string "continent"
    t.string "flag"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_twda_countries_on_code", unique: true
  end

  create_table "twda_deck_cards", force: :cascade do |t|
    t.bigint "twda_deck_id", null: false
    t.bigint "card_id"
    t.integer "external_card_id", null: false
    t.string "kind", null: false
    t.integer "count", null: false
    t.integer "position", null: false
    t.string "printed_name", null: false
    t.string "suffix"
    t.string "unicity_suffix"
    t.string "card_types"
    t.text "comment"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["card_id", "twda_deck_id"], name: "index_twda_deck_cards_on_card_and_deck"
    t.index ["twda_deck_id", "external_card_id"], name: "index_twda_deck_cards_on_deck_and_external_card", unique: true
    t.check_constraint "count >= 1 AND count <= 999", name: "twda_deck_cards_count"
    t.check_constraint "kind::text = ANY (ARRAY['crypt'::character varying::text, 'library'::character varying::text])", name: "twda_deck_cards_kind"
  end

  create_table "twda_decks", force: :cascade do |t|
    t.string "external_id", null: false
    t.bigint "twda_event_id", null: false
    t.string "name", null: false
    t.string "player"
    t.string "author"
    t.text "comment"
    t.integer "raven"
    t.integer "score_round_gw"
    t.decimal "score_round_vp", precision: 6, scale: 1
    t.decimal "score_finals_vp", precision: 6, scale: 1
    t.boolean "score_win"
    t.string "archetype_clan"
    t.string "archetype_label"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "auto_strategy_id"
    t.bigint "source_id"
    t.string "content_hash"
    t.datetime "collected_at"
    t.string "language"
    t.integer "version"
    t.index ["archetype_clan"], name: "index_twda_decks_on_archetype_clan"
    t.index ["archetype_label"], name: "index_twda_decks_on_archetype_label"
    t.index ["auto_strategy_id"], name: "index_twda_decks_on_auto_strategy_id"
    t.index ["external_id"], name: "index_twda_decks_on_external_id", unique: true
    t.index ["source_id"], name: "index_twda_decks_on_source_id"
    t.index ["twda_event_id"], name: "index_twda_decks_on_twda_event_id"
    t.check_constraint "score_round_gw IS NULL AND score_round_vp IS NULL AND score_finals_vp IS NULL AND score_win IS NULL OR score_round_gw IS NOT NULL AND score_round_vp IS NOT NULL AND score_finals_vp IS NOT NULL AND score_win IS NOT NULL", name: "twda_decks_score_all_or_none"
  end

  create_table "twda_events", force: :cascade do |t|
    t.text "identity_key", null: false
    t.string "name", null: false
    t.date "date", null: false
    t.date "end_date"
    t.string "place"
    t.string "format"
    t.string "url"
    t.boolean "online"
    t.boolean "finals"
    t.integer "players_count"
    t.integer "rounds"
    t.bigint "country_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["country_id"], name: "index_twda_events_on_country_id"
    t.index ["date"], name: "index_twda_events_on_date"
    t.index ["identity_key"], name: "index_twda_events_on_identity_key", unique: true
    t.check_constraint "players_count >= 0", name: "twda_events_players_count"
    t.check_constraint "rounds >= 0", name: "twda_events_rounds"
  end

  create_table "twda_strategy_corrections", force: :cascade do |t|
    t.string "external_id", null: false
    t.bigint "strategy_id"
    t.bigint "actor_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["external_id"], name: "index_twda_strategy_corrections_on_external_id", unique: true
    t.index ["strategy_id"], name: "index_twda_strategy_corrections_on_strategy_id"
  end

  create_table "user_llm_credentials", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "llm_model_id", null: false
    t.text "api_key", null: false
    t.string "key_last4", null: false
    t.boolean "active", default: true, null: false
    t.datetime "validated_at", null: false
    t.string "last_error"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["llm_model_id"], name: "index_user_llm_credentials_on_llm_model_id"
    t.index ["user_id"], name: "index_user_llm_credentials_on_user_id", unique: true
  end

  create_table "user_roles", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "role_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["role_id"], name: "index_user_roles_on_role_id"
    t.index ["user_id", "role_id"], name: "index_user_roles_on_user_id_and_role_id", unique: true
    t.index ["user_id"], name: "index_user_roles_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "username", null: false
    t.datetime "confirmed_at"
    t.boolean "prioritize_style", default: true, null: false
    t.index "lower((email_address)::text)", name: "index_users_on_lower_email_address", unique: true
    t.index ["username"], name: "index_users_on_username", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "assistant_attachments", "assistant_conversations", column: "conversation_id", on_delete: :cascade
  add_foreign_key "assistant_attachments", "assistant_questions", column: "question_id", on_delete: :cascade
  add_foreign_key "assistant_attachments", "users", on_delete: :cascade
  add_foreign_key "assistant_conversations", "decks", on_delete: :nullify
  add_foreign_key "assistant_conversations", "users"
  add_foreign_key "assistant_daily_usages", "users", on_delete: :cascade
  add_foreign_key "assistant_questions", "assistant_conversations", column: "conversation_id", on_delete: :cascade
  add_foreign_key "assistant_questions", "users"
  add_foreign_key "banlist_entries", "banlists"
  add_foreign_key "banlist_entries", "cards", on_delete: :restrict
  add_foreign_key "card_artists", "artists"
  add_foreign_key "card_artists", "cards", on_delete: :cascade
  add_foreign_key "card_attributes", "cards", on_delete: :cascade
  add_foreign_key "card_card_types", "card_types"
  add_foreign_key "card_card_types", "cards", on_delete: :cascade
  add_foreign_key "card_clans", "cards", on_delete: :cascade
  add_foreign_key "card_clans", "clans"
  add_foreign_key "card_discipline_requirements", "cards", on_delete: :cascade
  add_foreign_key "card_discipline_requirements", "disciplines"
  add_foreign_key "card_disciplines", "cards", on_delete: :cascade
  add_foreign_key "card_disciplines", "disciplines"
  add_foreign_key "card_ruling_references", "card_rulings"
  add_foreign_key "card_rulings", "cards"
  add_foreign_key "card_rulings", "sources"
  add_foreign_key "card_translations", "cards"
  add_foreign_key "card_translations", "sources"
  add_foreign_key "card_versions", "cards"
  add_foreign_key "card_versions", "sources"
  add_foreign_key "collection_import_rows", "collection_imports", on_delete: :cascade
  add_foreign_key "collection_import_rows", "printings", on_delete: :nullify
  add_foreign_key "collection_imports", "users", on_delete: :cascade
  add_foreign_key "collection_items", "printings", on_delete: :restrict
  add_foreign_key "collection_items", "users", on_delete: :cascade
  add_foreign_key "deck_cards", "cards", on_delete: :restrict
  add_foreign_key "deck_cards", "decks", on_delete: :cascade
  add_foreign_key "deck_twda_origins", "decks", on_delete: :cascade
  add_foreign_key "deck_twda_origins", "twda_decks", on_delete: :nullify
  add_foreign_key "decks", "banlists", column: "validated_banlist_id", on_delete: :restrict
  add_foreign_key "decks", "formats", on_delete: :restrict
  add_foreign_key "decks", "rulesets", column: "validated_ruleset_id", on_delete: :restrict
  add_foreign_key "decks", "strategies", column: "auto_strategy_id", on_delete: :restrict
  add_foreign_key "decks", "strategies", column: "corrected_strategy_id", on_delete: :restrict
  add_foreign_key "decks", "users", on_delete: :cascade
  add_foreign_key "import_run_counts", "import_runs", on_delete: :cascade
  add_foreign_key "import_runs", "sources"
  add_foreign_key "import_runs", "users"
  add_foreign_key "knowledge_chunks", "sources"
  add_foreign_key "knowledge_submissions", "import_runs"
  add_foreign_key "llm_models", "llm_providers"
  add_foreign_key "precon_cards", "cards", on_delete: :cascade
  add_foreign_key "precon_cards", "precons", on_delete: :cascade
  add_foreign_key "precons", "card_sets", on_delete: :cascade
  add_foreign_key "printing_segments", "printings", on_delete: :cascade
  add_foreign_key "printings", "card_sets"
  add_foreign_key "printings", "cards", on_delete: :cascade
  add_foreign_key "printings", "sources"
  add_foreign_key "rulesets", "formats"
  add_foreign_key "sessions", "users"
  add_foreign_key "strategy_combo_signatures", "strategies", on_delete: :restrict
  add_foreign_key "strategy_config_audit_changes", "strategy_config_audits", column: "config_audit_id", on_delete: :cascade
  add_foreign_key "strategy_correction_audits", "decks", on_delete: :cascade
  add_foreign_key "strategy_crypt_requirements", "strategy_combo_signatures", column: "combo_signature_id", on_delete: :cascade
  add_foreign_key "strategy_signals", "strategies", on_delete: :cascade
  add_foreign_key "strategy_signature_cards", "strategy_combo_signatures", column: "combo_signature_id", on_delete: :cascade
  add_foreign_key "twda_archetype_disciplines", "twda_decks", on_delete: :cascade
  add_foreign_key "twda_deck_cards", "cards", on_delete: :nullify
  add_foreign_key "twda_deck_cards", "twda_decks", on_delete: :cascade
  add_foreign_key "twda_decks", "sources"
  add_foreign_key "twda_decks", "strategies", column: "auto_strategy_id", on_delete: :restrict
  add_foreign_key "twda_decks", "twda_events", on_delete: :restrict
  add_foreign_key "twda_events", "twda_countries", column: "country_id", on_delete: :restrict
  add_foreign_key "twda_strategy_corrections", "strategies", on_delete: :restrict
  add_foreign_key "user_llm_credentials", "llm_models"
  add_foreign_key "user_llm_credentials", "users"
  add_foreign_key "user_roles", "roles"
  add_foreign_key "user_roles", "users", on_delete: :cascade
end
