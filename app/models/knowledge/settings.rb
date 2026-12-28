module Knowledge
  # The index's parameters, from the environment (KNW-12).
  class Settings
    TEXTS = {
      "KNOWLEDGE_OLLAMA_URL" => "http://127.0.0.1:11434",
      "KNOWLEDGE_EMBEDDING_MODEL" => "qwen3-embedding:4b"
    }.freeze
    INTEGERS = {
      "KNOWLEDGE_EMBEDDING_DIMENSIONS" => 1024,
      "KNOWLEDGE_EMBEDDING_QUERY_TIMEOUT_SECONDS" => 30,
      "KNOWLEDGE_EMBEDDING_INDEX_TIMEOUT_SECONDS" => 600,
      "KNOWLEDGE_EMBEDDING_BATCH_SIZE" => 8,
      "KNOWLEDGE_CHUNK_MAX_CHARS" => 4000,
      "KNOWLEDGE_SEARCH_K" => 8,
      "KNOWLEDGE_CANDIDATES" => 40,
      "KNOWLEDGE_RRF_K" => 60,
      "KNOWLEDGE_QUERY_MAX_CHARS" => 500
    }.freeze
    URL = "KNOWLEDGE_OLLAMA_URL".freeze
    # A share of the published sections, so it lives in (0, 1].
    RATIOS = { "KNOWLEDGE_MIN_SECTION_RATIO" => 0.8 }.freeze

    Values = Data.define(:ollama_url, :embedding_model, :embedding_dimensions, :embedding_query_timeout_seconds,
                         :embedding_index_timeout_seconds, :embedding_batch_size, :chunk_max_chars, :search_k,
                         :candidates, :rrf_k, :query_max_chars, :min_section_ratio)

    def self.current = from_env(ENV)

    def self.from_env(env, logger: Rails.logger)
      values = {}
      TEXTS.each { |name, default| values[name] = env[name].presence || default }
      values[URL] = url(env, URL, TEXTS.fetch(URL), logger)
      INTEGERS.each { |name, default| values[name] = integer(env, name, default, logger) }
      RATIOS.each { |name, default| values[name] = ratio(env, name, default, logger) }
      Values.new(**values.transform_keys { _1.delete_prefix("KNOWLEDGE_").downcase.to_sym })
    end

    def self.integer(env, name, default, logger)
      read(env, name, default, logger, "um inteiro positivo") do |text|
        value = Integer(text, 10, exception: false)
        value if value&.positive?
      end
    end

    def self.url(env, name, default, logger)
      read(env, name, default, logger, "um endereço http(s)") do |text|
        uri = URI.parse(text)
        text if uri.is_a?(URI::HTTP) && uri.host.present?
      rescue URI::InvalidURIError
        nil
      end
    end

    def self.ratio(env, name, default, logger)
      read(env, name, default, logger, "um número entre 0 e 1") do |text|
        value = Float(text, exception: false)
        value if value && value > 0 && value <= 1
      end
    end

    # Unset or blank is the default, silently; anything invalid is logged.
    def self.read(env, name, default, logger, expected)
      text = env[name]
      return default if text.blank?

      yield(text) || begin
        logger.warn("#{name}: #{text.inspect} não é #{expected}; usando #{default}")
        default
      end
    end
    private_class_method :integer, :url, :ratio, :read
  end
end
