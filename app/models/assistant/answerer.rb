module Assistant
  # One question: what is being asked, what the index holds about it, and what
  # the model says from that.
  class Answerer
    INTENTS = %w[card_search rules_question ruling_question archetype_research deck_building deck_analysis
                 card_recommendation combo_research tournament_analysis general_strategy].freeze
    RULES_INTENTS = %w[rules_question ruling_question].freeze
    TWDA_INTENTS = %w[archetype_research tournament_analysis].freeze

    def initialize(question, settings: Settings.current)
      @question = question
      @settings = settings
      @input_tokens = @output_tokens = 0
    end

    def call
      @provider = Provider.for_question(@question, settings: @settings)
      @deadline = @question.started_at + @provider.timeout_seconds
      intent, query = classify
      retrieval_started = Time.current
      result = search(intent, query)
      retrieval_ms = elapsed(retrieval_started)
      generation_started = Time.current
      answer, proposal = respond(intent, result)

      { intent:, search_query: query, answer:, proposal:, retrieved: retrieved(result.hits), retrieval_ms:,
        generation_ms: elapsed(generation_started), provider: @provider.name, model: @provider.model,
        input_tokens: @input_tokens, output_tokens: @output_tokens }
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

      def search(intent, query)
        Retrieval::HybridSearch.new(query, intent: RULES_INTENTS.include?(intent) ? :rules : :general,
                                           include_twda: TWDA_INTENTS.include?(intent)).call
      end

      # A question that demands evidence and found none is not even sent (AST-18).
      def respond(intent, result)
        context = Context.new(question: @question, hits: result.hits, provider: @provider, settings: @settings, deck:)
        reply = Guard::STRICT.include?(intent) && result.hits.empty? ? Reply::EMPTY : generate(context)

        answer = Guard.new(reply, intent:, evidence: context.evidence, banlist: Banlist.current).call
        proposal = Proposal.new(deck, reply.changes, settings: @settings).call if deck
        answer["refusal"] &&= proposal.nil?

        [ answer.merge("degraded" => result.degraded?, "reduced" => context.reduced?), proposal ]
      end

      # The owner's own deck; gone once deleted (AST-10).
      def deck
        linked = @question.conversation.deck
        linked if linked && linked.user_id == @question.user_id
      end

      def elapsed(from) = ((Time.current - from) * 1000).round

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
