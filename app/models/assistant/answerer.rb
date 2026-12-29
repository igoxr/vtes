module Assistant
  # One question: what is being asked, what the index holds about it, and what
  # the model says from that.
  class Answerer
    INTENTS = %w[card_search rules_question ruling_question archetype_research deck_building deck_analysis
                 card_recommendation combo_research tournament_analysis general_strategy].freeze

    def initialize(question, settings: Settings.current)
      @question = question
      @settings = settings
      @input_tokens = @output_tokens = 0
    end

    def call
      @provider = Provider.for(@question.user, settings: @settings)
      @deadline = @question.started_at + @provider.timeout_seconds
      intent, query = classify
      result = Retrieval::HybridSearch.new(query).call
      context = Context.new(question: @question, hits: result.hits, provider: @provider, settings: @settings)
      reply = generate(context)

      { intent:, search_query: query, answer: { parts: reply.parts }, retrieved: retrieved(result.hits),
        provider: @provider.name, model: @provider.model, input_tokens: @input_tokens, output_tokens: @output_tokens }
    end

    private
      def classify
        reply = complete(Prompts::CLASSIFY, Context.classification(@question, settings: @settings), Reply::INTENT_SCHEMA,
                         max_tokens: 200)
        data = Reply.json(reply)
        intent = data["intent"].to_s
        query = data["query"].to_s.strip.presence || @question.content
        [ INTENTS.include?(intent) ? intent : "unknown", query.first(Knowledge::Settings.current.query_max_chars) ]
      end

      def generate(context)
        Reply.parse(complete(Prompts::ANSWER, context.to_s, Reply::ANSWER_SCHEMA, max_tokens: @provider.max_output_tokens))
      end

      # Both calls share the question's total time.
      def complete(system, user, schema, max_tokens:)
        timeout = (@deadline - Time.current).floor
        raise Ai::Chat::Error.new(:timeout) unless timeout.positive?

        response = Ai::Chat.for(@provider).complete(system:, user:, schema:, max_tokens:, timeout:)
        @input_tokens += response.input_tokens.to_i
        @output_tokens += response.output_tokens.to_i
        response.text
      end

      def retrieved(hits)
        hits.map { { chunk_id: _1.chunk.id, score: _1.score } }
      end
  end
end
