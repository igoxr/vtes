module Assistant
  # Accepts a question: checks it, takes one unit of quota and queues the job.
  class Ask
    Result = Data.define(:question, :error) do
      def ok? = error.nil?
    end

    def initialize(user:, content:, conversation: nil, deck: nil, attachment: nil, settings: Settings.current)
      @user = user
      @content = content.to_s.strip
      @conversation = conversation
      @deck = deck
      @attachment = attachment
      @settings = settings
    end

    def call
      return refuse(:blank) if @content.empty?
      return refuse(:too_long) if @content.length > @settings.message_max_chars

      if @attachment
        @file = Upload.read(@attachment)
        return refuse(@file.error) if @file.error
      end

      @provider = Provider.for(@user, settings: @settings)
      question = store or return refuse(@refusal)
      enqueue(question)
      Result.new(question:, error: nil)
    rescue Ai::Chat::Error => error
      # The provider cannot be used: no question and no quota unit (AST-40, AST-46).
      refuse(error.kind)
    end

    private
      def refuse(error) = Result.new(question: nil, error:)

      # The question and its unit of quota exist together or not at all.
      def store
        day = Quota.today(settings: @settings)
        Question.transaction(requires_new: true) do
          conversation = @conversation || Conversation.create!(user: @user, deck: @deck, with_deck: !@deck.nil?,
                                                               title: @content.squish.truncate(Conversation::TITLE_LENGTH))
          question = Question.create!(conversation:, user: @user, content: @content, day:, provider: @provider.name,
                                      model: @provider.model, credential_id: @provider.credential_id)
          attach(question) if @file
          unless Quota.consume!(@user.id, day, limit: @settings.daily_limit)
            @refusal = :limit
            raise ActiveRecord::Rollback
          end
          conversation.touch
          question
        end
      rescue ActiveRecord::RecordNotUnique
        # The partial index: this user already has a question waiting (AST-06).
        @refusal = :pending
        nil
      end

      # The SQL log at debug level would print the file (ATT-25).
      def attach(question)
        create = proc do
          Attachment.create!(conversation: question.conversation, question:, user: @user, filename: @file.filename,
                             byte_size: @file.byte_size, content: @file.content)
        end
        ActiveRecord::Base.logger ? ActiveRecord::Base.logger.silence(&create) : create.call
      end

      def enqueue(question)
        AnswerJob.perform_later(question.id)
      rescue StandardError => error
        Rails.logger.error("assistente: pergunta #{question.id} não entrou na fila (#{error.class})")
        question.fail!(:enqueue)
      end
  end
end
