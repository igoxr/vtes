require "test_helper"

class Knowledge::ChunkTest < ActiveSupport::TestCase
  test "KNW-09 the database the migrations build has the vector extension" do
    assert ActiveRecord::Base.connection.extension_enabled?("vector")
    assert_match(/enable_extension "vector"/, Rails.root.join("db/migrate/20261229000001_enable_vector_extension.rb").read)
  end

  test "KNW-13 db/schema.rb is what the database dumps" do
    dumped = StringIO.new
    ActiveRecord::SchemaDumper.dump(ActiveRecord::Base.connection_pool, dumped)
    body = ->(text) { text[text.index("ActiveRecord::Schema")..].sub(/define\(version: [\d_]+\)/, "define") }

    assert_equal body.call(Rails.root.join("db/schema.rb").read), body.call(dumped.string)
    assert_includes dumped.string, 't.vector "embedding"'
  end

  test "VIN-05 the index lives in PostgreSQL and no other datastore is added" do
    assert_equal [ "postgresql" ], ActiveRecord::Base.configurations.configs_for.map(&:adapter).uniq
    assert_no_match(/^\s*gem "(redis|qdrant|pinecone|elasticsearch|opensearch|sqlite3)/, Rails.root.join("Gemfile").read)
    assert ActiveRecord::Base.connection.table_exists?("knowledge_chunks")
  end
end
