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
      @record = { prompt_version: Prompts::VERSION }
      @diagnostic = { "stage" => "provider" }
    end

    def call
      @provider = Provider.for_question(@question, settings: @settings)
      @deadline = @question.started_at + @provider.timeout_seconds
      stage("classification")
      intent, query = classify
      @record.merge!(intent:, search_query: query)
      stage("retrieval")
      result = timed(:retrieval_ms) { search(intent, query) }
      @diagnostic["hits"] = result.hits.size
      stage("generation")
      @record[:retrieved] = retrieved(result.hits)
      answer, proposal = timed(:generation_ms) { respond(intent, query, result) }

      # A key that answered is not in error any more.
      UserLlmCredential.where(id: @provider.credential_id).update_all(last_error: nil) if @provider.credential_id

      record.merge(answer:, proposal:)
    end

    # What is known so far about how the answer was produced; a failed question
    # keeps it too (AST-53).
    def record
      return @record.merge(diagnostic: @diagnostic) unless @provider

      @record.merge(diagnostic: @diagnostic, provider: @provider.name, model: @provider.model, input_tokens: @input_tokens,
                    output_tokens: @output_tokens, estimated_cost:)
    end

    private
      # Codes and counts only: never text (RSN-08).
      def stage(name) = @diagnostic["stage"] = name

      # With a single call allowed it goes to the answer, under the strict path.
      def classify
        return [ "unknown", @question.content.first(Knowledge::Settings.current.query_max_chars) ] if @settings.max_llm_calls < 2

        reply = complete(Prompts::CLASSIFY, Context.classification(@question, settings: @settings), Reply::INTENT_SCHEMA,
                         max_tokens: @provider.remote ? @provider.max_output_tokens : 200)
        data = Reply.json(reply)
        intent = data["intent"].to_s
        query = data["query"].to_s.strip.presence || @question.content
        [ INTENTS.include?(intent) ? intent : "unknown", query.first(Knowledge::Settings.current.query_max_chars) ]
      end

      # The search's SELECTs carry the query, which the model may write from the file (ATT-25).
      def search(intent, query)
        Question.without_sql_log do
          Retrieval::HybridSearch.new(query, intent: RULES_INTENTS.include?(intent) ? :rules : :general,
                                             include_twda: TWDA_INTENTS.include?(intent)).call
        end
      end

      # A question that demands evidence and found none is not even sent (AST-18).
      def respond(intent, query, result)
        context = Context.new(question: @question, hits: result.hits, provider: @provider, settings: @settings, deck:,
                              attachment:, queries: [ @question.content, query ])
        # The file is evidence for anything but a rule (ATT-32).
        called = result.hits.any? || !Guard::STRICT.include?(intent) || (attachment.present? && !RULES_INTENTS.include?(intent))
        if called && (sent = context.excerpts)
          @diagnostic.merge!("excerpts_sent" => sent["excerpts"].size, "excerpts_total" => sent["total"])
        end
        reply = called ? generate(context) : Reply::EMPTY

        stage("validation")
        # Both look up in the catalog the card names the model wrote.
        answer = Question.without_sql_log { Guard.new(reply, intent:, evidence: context.evidence, banlist: Banlist.current).call }
        note(reply, context, answer)
        proposal = Question.without_sql_log { Proposal.new(deck, reply.changes, settings: @settings).call } if deck

        answer["attachment"] = context.excerpts if called && context.excerpts
        [ answer.merge("degraded" => result.degraded?, "reduced" => context.reduced?), proposal ]
      end

      def note(reply, context, answer)
        counts = { evidence: context.evidence.size, parts: reply.parts.size }
        @diagnostic.merge!("evidence" => counts[:evidence], "parts_received" => counts[:parts],
                           "parts_kept" => answer["parts"].size)
        @diagnostic["category"] = Reason.for_refusal(**counts) if answer["refusal"]
      end

      # The newest file of this conversation, as of this question (ATT-24, ATT-29).
      def attachment
        return @attachment if defined?(@attachment)

        @attachment = Attachment.where(conversation_id: @question.conversation_id, question_id: ..@question.id)
                                .order(:question_id).last
      end

      # The owner's own deck; gone once deleted (AST-10).
      def deck
        linked = @question.conversation.deck
        linked if linked && linked.user_id == @question.user_id
      end

      def timed(key)
        from = Time.current
        yield
      ensure
        @record[key] = ((Time.current - from) * 1000).round
      end

      # The local model costs nothing; a user's provider charges per million tokens.
      def estimated_cost
        return 0 unless @provider.remote

        model = LlmModel.joins(:llm_provider).find_by(slug: @provider.model, llm_providers: { slug: @provider.name })
        (@input_tokens * model.input_price_per_mtok + @output_tokens * model.output_price_per_mtok) / 1_000_000 if model
      end

      def generate(context)
        Reply.parse(complete(Prompts::ANSWER, context.to_s, Reply::ANSWER_SCHEMA, max_tokens: @provider.max_output_tokens))
      end

      # Both calls share the question's total time.
      def complete(system, user, schema, max_tokens:)
        timeout = (@deadline - Time.current).floor
        raise Ai::Chat::Error.new(:timeout) unless timeout.positive?

        response = Ai::Chat.for(@provider).complete(system:, user:, schema:, max_tokens:, timeout:)
        count(response)
        # An answer past the question's total time is not an answer (AST-48).
        raise Ai::Chat::Error.new(:timeout) if Time.current > @deadline

        response.text
      rescue Ai::Chat::Error => error
        # A cut or refused answer is still charged for (AST-53).
        count(error)
        raise
      end

      def count(usage)
        @input_tokens += usage.input_tokens.to_i
        @output_tokens += usage.output_tokens.to_i
      end

      def retrieved(hits)
        hits.map { { chunk_id: _1.chunk.id, score: _1.score } }
      end
  end
end
