require "test_helper"

class CardTest < ActiveSupport::TestCase
  NULLABLE_ATTRIBUTES = %w[
    aka flavor_text banned path capacity crypt_group
    pool_cost blood_cost conviction_cost requirement library_capacity
  ].freeze

  def raw_insert(kind:, **columns)
    values = { id: 999_001, kind: kind, name: "Raw", card_type: "Vampire" }.merge(columns)
    quoted = values.values.map { |value| Card.connection.quote(value) }
    Card.connection.execute(<<~SQL)
      INSERT INTO cards (#{values.keys.join(", ")}, created_at, updated_at)
      VALUES (#{quoted.join(", ")}, NOW(), NOW())
    SQL
  end

  test "persists the explicit VEKN id and has no sequence" do
    card = Card.create!(id: 200_001, kind: :crypt, name: "Aabbt Kindred", card_type: "Vampire")
    assert_equal 200_001, card.reload.id
    assert_nil Card.connection.select_value("SELECT pg_get_serial_sequence('cards', 'id')")
    assert_nil Card.columns_hash["id"].default
    assert_nil Card.columns_hash["id"].default_function
  end

  test "search columns default to empty strings and path is common to both kinds" do
    raw_insert(kind: "library", card_type: "Master", path: "Path of Caine")
    card = Card.find(999_001)
    assert_equal "", card.name_search
    assert_equal "", card.text_search
    assert_equal "Path of Caine", card.path

    crypt = Card.create!(id: 200_002, kind: :crypt, name: "Crypt", card_type: "Vampire", path: "Path of Death and the Soul")
    assert_equal "Path of Death and the Soul", crypt.reload.path
  end

  test "database rejects an invalid kind" do
    error = assert_raises(ActiveRecord::CheckViolation) { raw_insert(kind: "token") }
    assert_match '"cards_kind"', error.message
  end

  test "database rejects a crypt card with a pool cost" do
    error = assert_raises(ActiveRecord::CheckViolation) { raw_insert(kind: "crypt", pool_cost: "1") }
    assert_match "cards_kind_columns", error.message
  end

  test "database rejects a library card with capacity" do
    error = assert_raises(ActiveRecord::CheckViolation) { raw_insert(kind: "library", capacity: 5) }
    assert_match "cards_kind_columns", error.message
  end

  test "kind scopes split crypt and library" do
    crypt = Card.create!(id: 200_001, kind: :crypt, name: "Aabbt Kindred", card_type: "Vampire")
    library = Card.create!(id: 100_001, kind: :library, name: "Abactor", card_type: "Action")
    assert_equal [ crypt ], Card.crypt.to_a
    assert_equal [ library ], Card.library.to_a
  end

  test "to_param is the id followed by the name slug" do
    card = Card.new(id: 200_001, name: "Aabbt Kindred")
    assert_equal "200001-aabbt-kindred", card.to_param
  end

  test "empty attributes stay nil" do
    card = Card.create!(id: 200_001, kind: :crypt, name: "Aabbt Kindred", card_type: "Vampire").reload
    NULLABLE_ATTRIBUTES.each { |attribute| assert_nil card[attribute], attribute }
  end

  test "no catalog table stores json" do
    tables = Card.connection.tables
    assert_includes tables, "cards"
    assert_includes tables, "card_sets"

    json_columns = tables.flat_map do |table|
      Card.connection.columns(table).select { |column| column.sql_type.in?(%w[json jsonb]) }.map { |column| "#{table}.#{column.name}" }
    end
    # Chunk metadata and the assistant's record of an answer are not domain data (AD-037).
    assert_empty json_columns - [ "knowledge_chunks.metadata", "assistant_questions.answer", "assistant_questions.proposal",
                                  "assistant_questions.retrieved", "assistant_questions.diagnostic" ]
  end
end
