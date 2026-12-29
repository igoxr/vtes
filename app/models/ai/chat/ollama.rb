module Ai
  module Chat
    # The local model, through the native API: it takes the context size and the
    # answer format per call (AD-079).
    class Ollama < Http
      BASE_URL = "http://127.0.0.1:11434".freeze

      def complete(system:, user:, schema:, max_tokens:, timeout:)
        data = parse(call(:post, "api/chat", timeout:, body: {
          model: @choice.model, stream: false, think: false, format: schema,
          options: { num_ctx: @choice.context_window, num_predict: max_tokens, temperature: 0.2 },
          messages: [ { role: "system", content: system }, { role: "user", content: user } ]
        }))
        used = { input_tokens: data["prompt_eval_count"], output_tokens: data["eval_count"] }
        raise Error.new(:invalid_output, code: "output_limit", **used) if data["done_reason"] == "length"

        answer(data.dig("message", "content"), **used)
      end
    end
  end
end
