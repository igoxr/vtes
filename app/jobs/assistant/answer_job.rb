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
      question.fail!(error.kind, answerer&.record || {})
    rescue StandardError
      question&.fail!(:internal, answerer&.record || {})
      raise
    end
  end
end
