module Ai
  # Every chat completion goes through one of these adapters, chosen by the
  # provider's configuration (AST-33). Each answers complete; the remote ones
  # also validate! a key.
  module Chat
    class Error < StandardError
      attr_reader :kind

      def initialize(kind, message = kind.to_s)
        super(message)
        @kind = kind.to_sym
      end
    end

    Response = Data.define(:text, :input_tokens, :output_tokens)

    ADAPTERS = {
      "ollama" => "Ai::Chat::Ollama",
      "openai" => "Ai::Chat::OpenaiCompatible",
      "openai_compatible" => "Ai::Chat::OpenaiCompatible",
      "anthropic" => "Ai::Chat::Anthropic"
    }.freeze

    def self.for(choice)
      return Fake.new(choice) if Rails.configuration.x.ai.chat == :fake

      ADAPTERS.fetch(choice.adapter_key).constantize.new(choice)
    end
  end
end
