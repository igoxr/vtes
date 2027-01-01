module Assistant
  # What the model reads besides its instructions: one delimited block of data.
  class Context
    OPEN = "<<<DADOS".freeze
    CLOSE = "DADOS>>>".freeze

    # The delimiters can only be written by the application.
    def self.clean(text) = text.to_s.gsub(/<{3,}|>{3,}/) { _1[0, 2] }

    def self.history(question, settings:)
      question.conversation.questions.completed.where(id: ...question.id).reorder(id: :desc)
              .limit(settings.history_turns).to_a.reverse.map do |turn|
        answer = Array(turn.answer&.fetch("parts", nil)).map { _1["text"] }.join(" ")
        clean("Usuário: #{turn.content}\nAssistente: #{answer}".truncate(600))
      end
    end

    def self.classification(question, settings:)
      "#{OPEN}\n#{history(question, settings:).join("\n")}\n#{CLOSE}\nPergunta: #{clean(question.content)}"
    end

    # Below this a passage says nothing.
    MIN_PASSAGE = 500

    def initialize(question:, hits:, provider:, settings:, deck: nil, attachment: nil, queries: [])
      @question = question
      @deck = deck
      @hits = hits
      @provider = provider
      @settings = settings
      @attachment = attachment
      @queries = queries
    end

    # Which excerpts of the file went in, out of how many; never their text.
    def excerpts
      build
      @excerpts
    end

    # What the model received, by id.
    def evidence
      build
      @evidence
    end

    # Something was left out to fit the model (AST-31).
    def reduced?
      build
      @reduced
    end

    def to_s
      build
      "#{OPEN}\n#{@body}\n#{CLOSE}\nPergunta: #{Context.clean(@question.content)}"
    end

    private
      # The deck is never cut. History goes first, oldest first, then the
      # lowest-ranked passages; the last one left is shortened (AST-31).
      def build
        return if @body

        deck = @deck ? DeckContext.new(@deck).evidence : []
        history = Context.history(@question, settings: @settings)
        passages = @hits.each_with_index.map { Evidence.from_hit("S#{_2 + 1}", _1) }
        attached = attached_evidence(deck)
        @reduced = false

        size = -> { render(history, passages, deck + attached).length }
        while size.call > limit
          @reduced = true
          if history.any?
            history.shift
          elsif passages.size > 1
            passages.pop
          else
            shorten(passages, size.call - limit)
            break
          end
        end

        @evidence = passages + deck + attached
        @body = render(history, passages, deck + attached)
      end

      # The local model reads more when there is a file (ATT-22).
      def limit
        return @settings.local_attachment_context_max_chars if @attachment && !@provider.remote

        @provider.context_max_chars
      end

      # Half of what the deck leaves is the file's (ATT-22, ATT-28).
      def attached_evidence(deck)
        return [] unless @attachment

        all = Excerpts.split(@attachment.content)
        picked = Excerpts.pick(all, @queries, room: (limit - render([], [], deck).length) / 2)
        raise Ai::Chat::Error.new(:deck_too_large) unless picked

        @excerpts = { "id" => @attachment.id, "total" => all.size,
                      "excerpts" => picked.map { { "id" => _1.id, "lines" => [ _1.first_line, _1.last_line ] } } }
        picked.map { Evidence.attachment(_1) }
      end

      def shorten(passages, excess)
        last = passages.first
        room = last ? last.passage.length - excess - 1 : 0
        raise Ai::Chat::Error.new(:deck_too_large) if room < MIN_PASSAGE && @deck
        return unless last

        passages[0] = last.with(passage: last.passage.first([ room, MIN_PASSAGE ].max))
      end

      def render(history, passages, deck)
        (history + (passages + deck).map { passage(_1) }).join("\n\n")
      end

      def passage(evidence) = "[#{evidence.id}] #{Context.clean(evidence.passage)}"
  end
end
