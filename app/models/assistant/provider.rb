module Assistant
  # Who answers a user's question, and within which limits.
  class Provider
    Choice = Data.define(:name, :model, :adapter_key, :base_url, :api_key, :credential_id, :remote,
                         :timeout_seconds, :context_max_chars, :max_output_tokens, :context_window)

    def self.for(_user, settings: Settings.current)
      Choice.new(name: "ollama", model: settings.ollama_model, adapter_key: "ollama", base_url: settings.ollama_url,
                 api_key: nil, credential_id: nil, remote: false, timeout_seconds: settings.local_timeout_seconds,
                 context_max_chars: settings.local_context_max_chars, max_output_tokens: settings.local_max_output_tokens,
                 context_window: settings.ollama_context_length)
    end
  end
end
