module Assistant
  # Who answers a user's question, and within which limits. A user's active
  # credential prevails; when it cannot be used the question fails, it never goes
  # to another provider (AST-37, AST-40).
  class Provider
    Choice = Data.define(:name, :model, :adapter_key, :base_url, :api_key, :credential_id, :remote,
                         :timeout_seconds, :context_max_chars, :max_output_tokens, :context_window)

    def self.for(user, settings: Settings.current)
      credential = UserLlmCredential.find_by(user_id: user.id, active: true)
      credential ? remote(credential, settings) : local(settings)
    end

    # The job uses what was recorded when the question was asked, or nothing.
    def self.for_question(question, settings: Settings.current)
      return local(settings) unless question.credential_id

      credential = UserLlmCredential.find_by(id: question.credential_id, user_id: question.user_id, active: true)
      choice = remote(credential, settings) if credential
      same = choice && choice.name == question.provider && choice.model == question.model
      raise Ai::Chat::Error.new(:provider_unavailable) unless same

      choice
    end

    def self.record_failure(credential_id, kind)
      UserLlmCredential.where(id: credential_id).update_all(last_error: kind.to_s) if credential_id
    end

    def self.local(settings)
      raise Ai::Chat::Error.new(:unavailable) unless LlmProvider.fetch_default.active?

      Choice.new(name: "ollama", model: settings.ollama_model, adapter_key: "ollama", base_url: settings.ollama_url,
                 api_key: nil, credential_id: nil, remote: false, timeout_seconds: settings.local_timeout_seconds,
                 context_max_chars: settings.local_context_max_chars, max_output_tokens: settings.local_max_output_tokens,
                 context_window: settings.ollama_context_length)
    end

    def self.remote(credential, settings)
      model = credential.llm_model
      key = credential.readable_key
      problem = :provider_unavailable unless model.offered?
      problem ||= :credential_unreadable unless key
      if problem
        record_failure(credential.id, problem)
        raise Ai::Chat::Error.new(problem)
      end

      provider = model.llm_provider
      Choice.new(name: provider.slug, model: model.slug, adapter_key: provider.adapter_key, base_url: provider.api_base_url,
                 api_key: key, credential_id: credential.id, remote: true,
                 timeout_seconds: settings.remote_timeout_seconds, context_max_chars: settings.remote_context_max_chars,
                 max_output_tokens: settings.remote_max_output_tokens, context_window: model.context_window)
    end
    private_class_method :local, :remote
  end
end
