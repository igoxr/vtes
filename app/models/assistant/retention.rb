module Assistant
  # What time does to questions: the ones nobody will answer are failed, and the
  # old ones are deleted (AST-50, AST-57).
  class Retention
    def initialize(settings: Settings.current)
      @settings = settings
    end

    def expire(scope = Question.all)
      scope.pending.where(started_at: nil, created_at: ..@settings.queue_timeout_seconds.seconds.ago)
           .find_each { _1.fail!(:queue_timeout) }

      { remote: scope.where.not(credential_id: nil), local: scope.where(credential_id: nil) }.each do |where, questions|
        total = @settings.public_send("#{where}_timeout_seconds") + @settings.pending_grace_seconds
        questions.pending.where(started_at: ..total.seconds.ago).find_each { _1.fail!(:timeout) }
      end
    end

    def purge
      expire
      Question.where(created_at: ..@settings.retention_days.days.ago).delete_all
      Conversation.where.not(id: Question.select(:conversation_id)).delete_all
    end
  end
end
