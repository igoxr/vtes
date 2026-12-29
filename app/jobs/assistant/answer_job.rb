module Assistant
  class AnswerJob < ApplicationJob
    queue_as :assistant

    # Only the id travels: nothing secret or personal is stored with the job.
    def perform(question_id)
      question = Question.find_by(id: question_id)
      return unless question&.start!

      answerer = Answerer.new(question)
      question.complete!(answerer.call)
    rescue Ai::Chat::Error => error
      Rails.logger.warn("assistente: pergunta #{question.id} falhou (#{error.kind})")
      Provider.record_failure(question.credential_id, error.kind) if %i[auth quota provider provider_unavailable].include?(error.kind)
      question.fail!(error.kind, record_of(answerer, error.code))
    rescue StandardError => error
      question&.fail!(:internal, record_of(answerer, error.class.name))
      raise
    end

    private
      def record_of(answerer, code)
        record = answerer&.record || {}
        record.merge(diagnostic: record.fetch(:diagnostic, {}).merge("code" => code).compact)
      end
  end
end
