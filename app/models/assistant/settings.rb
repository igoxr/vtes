module Assistant
  # Every parameter of the assistant, from the environment. Invalid values fall
  # back to the default and are logged, like Knowledge::Settings.
  class Settings
    TEXTS = {
      "ASSISTANT_OLLAMA_MODEL" => "qwen3:4b",
      "ASSISTANT_LIMIT_TIME_ZONE" => "America/Sao_Paulo",
      "ASSISTANT_PURGE_SCHEDULE" => "every day at 4am"
    }.freeze
    INTEGERS = {
      "ASSISTANT_OLLAMA_CONTEXT_LENGTH" => 8192,
      "ASSISTANT_LOCAL_TIMEOUT_SECONDS" => 600,
      "ASSISTANT_REMOTE_TIMEOUT_SECONDS" => 180,
      "ASSISTANT_QUEUE_TIMEOUT_SECONDS" => 900,
      "ASSISTANT_PENDING_GRACE_SECONDS" => 60,
      "ASSISTANT_MAX_LLM_CALLS" => 2,
      "ASSISTANT_MESSAGE_MAX_CHARS" => 2000,
      "ASSISTANT_HISTORY_TURNS" => 4,
      "ASSISTANT_LOCAL_CONTEXT_MAX_CHARS" => 6000,
      "ASSISTANT_LOCAL_ATTACHMENT_CONTEXT_MAX_CHARS" => 12_000,
      "ASSISTANT_REMOTE_CONTEXT_MAX_CHARS" => 16_000,
      "ASSISTANT_LOCAL_MAX_OUTPUT_TOKENS" => 700,
      "ASSISTANT_REMOTE_MAX_OUTPUT_TOKENS" => 16_000,
      "ASSISTANT_MAX_CHANGES" => 40,
      "ASSISTANT_DAILY_LIMIT" => 30,
      "ASSISTANT_RETENTION_DAYS" => 90
    }.freeze
    URL = "ASSISTANT_OLLAMA_URL".freeze
    ZONE = "ASSISTANT_LIMIT_TIME_ZONE".freeze

    Values = Data.define(*(TEXTS.keys + INTEGERS.keys + [ URL ]).map { _1.delete_prefix("ASSISTANT_").downcase.to_sym })

    def self.current = from_env(ENV)

    def self.from_env(env, logger: Rails.logger)
      values = {}
      TEXTS.each { |name, default| values[name] = env[name].presence || default }
      INTEGERS.each { |name, default| values[name] = integer(env, name, default, logger) }
      values[URL] = url(env, logger)
      values[ZONE] = zone(values[ZONE], logger)
      Values.new(**values.transform_keys { _1.delete_prefix("ASSISTANT_").downcase.to_sym })
    end

    def self.integer(env, name, default, logger)
      text = env[name]
      return default if text.blank?

      value = Integer(text, 10, exception: false)
      return value if value&.positive?

      logger.warn("#{name}: #{text.inspect} não é um inteiro positivo; usando #{default}")
      default
    end

    def self.zone(name, logger)
      return name if ActiveSupport::TimeZone[name]

      logger.warn("#{ZONE}: #{name.inspect} não é um fuso conhecido; usando #{TEXTS[ZONE]}")
      TEXTS[ZONE]
    end

    # Unset or invalid: the address the embeddings already use.
    def self.url(env, logger)
      fallback = Knowledge::Settings.from_env(env, logger:).ollama_url
      text = env[URL]
      return fallback if text.blank?

      uri = URI.parse(text) rescue nil
      return text if uri.is_a?(URI::HTTP) && uri.host.present?

      logger.warn("#{URL}: #{text.inspect} não é um endereço http(s); usando #{fallback}")
      fallback
    end
    private_class_method :integer, :url, :zone
  end
end
