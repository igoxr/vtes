module Ai
  module Chat
    class Anthropic < Http
      BASE_URL = "https://api.anthropic.com".freeze
      VERSION = "2023-06-01".freeze

      def complete(system:, user:, schema:, max_tokens:, timeout:)
        data = parse(call(:post, "v1/messages", timeout:, headers:, body: {
          model: @choice.model, max_tokens:, system: with_schema(system, schema),
          messages: [ { role: "user", content: user } ]
        }))
        used = { input_tokens: data.dig("usage", "input_tokens"), output_tokens: data.dig("usage", "output_tokens") }
        raise Error.new(:invalid_output, code: "output_limit", **used) if data["stop_reason"] == "max_tokens"
        raise Error.new(:invalid_output, code: "model_refused", **used) if data["stop_reason"] == "refusal"

        text = Array(data["content"]).filter_map { _1["text"] if _1["type"] == "text" }.join
        answer(text, **used)
      end

      def validate!(timeout: 20)
        parse(call(:get, "v1/models", timeout:, headers:))
        true
      end

      private
        def headers = { "x-api-key" => @choice.api_key, "anthropic-version" => VERSION }
    end
  end
end
