module Ai
  module Chat
    # OpenAI and the services that speak its protocol.
    class OpenaiCompatible < Http
      BASE_URL = "https://api.openai.com".freeze

      def complete(system:, user:, schema:, max_tokens:, timeout:)
        deadline = Time.current + timeout
        reply = post(system, user, max_tokens, timeout, format: { type: "json_schema", json_schema: { name: "resposta", schema: } })
        if reply.status == 400
          # Not every service takes a schema: ask for it in words instead.
          remaining = (deadline - Time.current).floor
          raise Error.new(:timeout) unless remaining.positive?

          reply = post(with_schema(system, schema), user, max_tokens, remaining)
        end

        data = parse(reply)
        choice = data.dig("choices", 0) || {}
        used = { input_tokens: data.dig("usage", "prompt_tokens"), output_tokens: data.dig("usage", "completion_tokens") }
        raise Error.new(:invalid_output, code: "output_limit", **used) if choice["finish_reason"] == "length"
        raise Error.new(:invalid_output, code: "model_refused", **used) if choice["finish_reason"] == "content_filter"

        answer(choice.dig("message", "content"), **used)
      end

      def validate!(timeout: 20)
        parse(call(:get, "v1/models", timeout:, headers:))
        true
      end

      private
        def post(system, user, max_tokens, timeout, format: nil)
          limit = @choice.adapter_key == "openai" ? :max_completion_tokens : :max_tokens
          body = { model: @choice.model, limit => max_tokens,
                   messages: [ { role: "system", content: system }, { role: "user", content: user } ] }
          body[:response_format] = format if format
          call(:post, "v1/chat/completions", timeout:, headers:, body:)
        end

        def headers = { "Authorization" => "Bearer #{@choice.api_key}" }
    end
  end
end
