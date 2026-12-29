module Assistant
  # The only path by which the assistant's words reach a deck: the owner's
  # confirmation (AST-25, AST-64..67).
  class ApplyProposal
    def initialize(question)
      @question = question
    end

    # :applied, :already, :not_applicable, :stale or :failed. Nothing is written
    # unless it is :applied.
    def call
      outcome = nil
      Question.transaction do
        @question.lock!
        outcome = judge
        next unless outcome == :applied

        deck.replace_lines!(Proposal.quantities(deck, @question.proposal["lines"]))
        @question.update!(applied_at: Time.current)
      end
      outcome
    rescue ActiveRecord::ActiveRecordError => error
      Rails.logger.warn("assistente: proposta #{@question.id} não aplicada (#{error.class})")
      :failed
    end

    private
      def deck = @question.conversation.deck

      # Under the deck lock, so nothing changes between the check and the write.
      def judge
        return :already if @question.applied_at
        return :not_applicable unless @question.proposal&.fetch("applicable", false)

        deck.lock!
        return :stale unless DeckContext.fingerprint(deck) == @question.proposal["fingerprint"]
        return :stale if Proposal.new_errors(deck, Proposal.quantities(deck, @question.proposal["lines"])).any?

        :applied
      end
  end
end
