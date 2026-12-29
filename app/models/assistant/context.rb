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

    def initialize(question:, hits:, provider:, settings:)
      @question = question
      @hits = hits
      @provider = provider
      @settings = settings
    end

    def to_s
      blocks = Context.history(@question, settings: @settings) +
               @hits.each_with_index.map { |hit, index| "[S#{index + 1}] #{Context.clean(hit.chunk.content)}" }
      "#{OPEN}\n#{blocks.join("\n\n")}\n#{CLOSE}\nPergunta: #{Context.clean(@question.content)}"
    end
  end
end
