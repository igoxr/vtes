require "test_helper"

class Knowledge::SettingsTest < ActiveSupport::TestCase
  DEFAULTS = {
    ollama_url: "http://127.0.0.1:11434", embedding_model: "qwen3-embedding:4b", embedding_dimensions: 1024,
    embedding_query_timeout_seconds: 30, embedding_index_timeout_seconds: 600, embedding_batch_size: 8,
    chunk_max_chars: 4000, search_k: 8, candidates: 40, rrf_k: 60, query_max_chars: 500, min_section_ratio: 0.8
  }.freeze

  def read(env)
    log = StringIO.new
    [ Knowledge::Settings.from_env(env, logger: Logger.new(log)).to_h, log.string ]
  end

  test "KNW-12 an absent environment gives the defaults, silently" do
    assert_equal [ DEFAULTS, "" ], read({})
  end

  test "KNW-12 every parameter is read from its variable" do
    env = DEFAULTS.to_h { |key, value| [ "KNOWLEDGE_#{key.upcase}", value.is_a?(String) ? "#{value}x" : (value == 0.8 ? "0.5" : "7") ] }

    env["KNOWLEDGE_OLLAMA_URL"] = "http://other:1"

    values, log = read(env)

    expected = DEFAULTS.to_h { |key, value| [ key, value.is_a?(String) ? "#{value}x" : (value == 0.8 ? 0.5 : 7) ] }
    assert_equal expected.merge(ollama_url: "http://other:1"), values
    assert_empty log
  end

  test "KNW-12 an Ollama address that is not an http URL falls back to the default and is logged" do
    [ "localhost:11434", "ftp://host", "http://", "http://ho st" ].each do |text|
      values, log = read("KNOWLEDGE_OLLAMA_URL" => text)

      assert_equal DEFAULTS, values, text
      assert_includes log, "KNOWLEDGE_OLLAMA_URL"
    end
  end

  test "KNW-12 an invalid value falls back to the default and is logged" do
    { "KNOWLEDGE_SEARCH_K" => [ "0", "-1", "abc", "1.5" ], "KNOWLEDGE_MIN_SECTION_RATIO" => [ "0", "1.1", "x" ] }.each do |name, texts|
      texts.each do |text|
        values, log = read(name => text)

        assert_equal DEFAULTS, values, "#{name}=#{text}"
        assert_includes log, name
      end
    end
  end
end
