require "test_helper"

class Ai::EmbeddingsTest < ActiveSupport::TestCase
  Settings = Knowledge::Settings

  def ollama(env = {}, &answer)
    @calls = []
    transport = lambda do |uri, json, timeout|
      @calls << [ uri.to_s, JSON.parse(json), timeout ]
      answer ? answer.call(JSON.parse(json)) : { embeddings: JSON.parse(json)["input"].map { [ 0.5, 0.5 ] } }.to_json
    end
    Ai::Embeddings::Ollama.new(Settings.from_env({ "KNOWLEDGE_EMBEDDING_DIMENSIONS" => "2" }.merge(env)), transport:)
  end

  def with_adapter(name)
    before = Rails.configuration.x.ai.embeddings
    Rails.configuration.x.ai.embeddings = name
    yield
  ensure
    Rails.configuration.x.ai.embeddings = before
  end

  test "VIN-01 the configured adapter answers the calls, with the same interface" do
    with_adapter(:ollama) { assert_instance_of Ai::Embeddings::Ollama, Ai::Embeddings.current }
    with_adapter(:fake) { assert_instance_of Ai::Embeddings::Fake, Ai::Embeddings.current }

    Ai::Embeddings::ADAPTERS.each_value do |name|
      %i[model dimensions embed_documents embed_query].each { assert name.constantize.method_defined?(_1), "#{name}##{_1}" }
    end
  end

  test "VIN-02 the test environment uses the fake, which needs no network" do
    adapter = Ai::Embeddings.current

    assert_instance_of Ai::Embeddings::Fake, adapter
    assert_equal adapter.embed_query("parity shift"), adapter.embed_documents([ "parity shift" ]).first
    assert_equal Ai::Embeddings::Fake::DIMENSIONS, adapter.embed_query("").size
  end

  test "LLM-06 documents and queries are embedded by the single configured model" do
    adapter = ollama("KNOWLEDGE_EMBEDDING_MODEL" => "some-model:1b")

    adapter.embed_documents([ "a", "b" ])
    adapter.embed_query("c")

    assert_equal [ "some-model:1b" ] * 2, @calls.map { _2["model"] }
    assert_equal [ 2, 2 ], @calls.map { _2["dimensions"] }
    assert_equal [ 600, 30 ], @calls.map(&:last)
    assert_equal [ "a", "b" ], @calls.first[1]["input"]
    assert_equal [ "#{Ai::Embeddings::Ollama::QUERY_INSTRUCTION}c" ], @calls.last[1]["input"]
    assert_equal "http://127.0.0.1:11434/api/embed", @calls.first.first
  end

  test "VIN-01 a failing or malformed provider answer is one error class" do
    [ ->(_) { raise Errno::ECONNREFUSED }, ->(_) { raise Net::ReadTimeout }, ->(_) { "not json" },
      ->(_) { { embeddings: [] }.to_json }, ->(_) { { embeddings: [ [ 1.0 ] ] }.to_json } ].each do |answer|
      assert_raises(Ai::Embeddings::Error) { ollama(&answer).embed_query("x") }
    end
  end
end
