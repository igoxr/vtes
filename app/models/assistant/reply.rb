module Assistant
  # The two shapes the model must answer in; anything else is a failure (AST-23).
  class Reply
    KINDS = %w[fato inferencia opiniao].freeze

    STRING = { type: "string" }.freeze
    object = ->(properties) { { type: "object", properties:, required: properties.keys.map(&:to_s), additionalProperties: false }.freeze }
    list = ->(items) { { type: "array", items: }.freeze }

    INTENT_SCHEMA = object.call(intent: STRING, query: STRING)
    ANSWER_SCHEMA = object.call(
      parts: list.call(object.call(kind: { type: "string", enum: KINDS }, text: STRING, rule: { type: "boolean" },
                                   sources: list.call(STRING))),
      conflicts: list.call(list.call(STRING)),
      quotes: list.call(object.call(card: STRING, text: STRING)),
      cards: list.call(STRING),
      changes: list.call(object.call(op: { type: "string", enum: %w[add remove set] }, card: STRING, quantity: { type: "integer" }))
    )

    Parsed = Data.define(:parts, :conflicts, :quotes, :cards, :changes)
    EMPTY = Parsed.new(parts: [], conflicts: [], quotes: [], cards: [], changes: [])

    # Models may wrap the JSON in a code fence or think out loud first.
    def self.json(text)
      body = text.to_s.sub(%r{\A\s*<think>.*?</think>}m, "").strip.delete_prefix("```json").delete_prefix("```").delete_suffix("```")
      data = JSON.parse(body)
      return without_nul(data) if data.is_a?(Hash)

      raise Ai::Chat::Error.new(:invalid_output, code: "malformed")
    rescue JSON::ParserError
      raise Ai::Chat::Error.new(:invalid_output, code: "malformed")
    end

    # PostgreSQL stores no NUL and quotes the text around it in its error (ATT-25).
    def self.without_nul(value)
      case value
      when Hash then value.to_h { |key, item| [ key, without_nul(item) ] }
      when Array then value.map { without_nul(_1) }
      when String then value.delete("\u0000")
      else value
      end
    end
    private_class_method :without_nul

    def self.parse(text)
      data = json(text)
      parts = strict(data.fetch("parts", nil)) do |part|
        next unless part.is_a?(Hash) && KINDS.include?(part["kind"]) && part["text"].is_a?(String)

        { "kind" => part["kind"], "text" => part["text"], "rule" => part["rule"] == true,
          "sources" => Array(part["sources"]).grep(String) }
      end

      Parsed.new(parts:, conflicts: Array(data["conflicts"]).select { _1.is_a?(Array) },
                 quotes: Array(data["quotes"]).select { _1.is_a?(Hash) },
                 cards: Array(data["cards"]).grep(String), changes: data["changes"])
    end

    def self.strict(list)
      raise Ai::Chat::Error.new(:invalid_output) unless list.is_a?(Array)

      list.map { yield(_1) || raise(Ai::Chat::Error.new(:invalid_output, code: "malformed")) }
    end
    private_class_method :strict
  end
end
