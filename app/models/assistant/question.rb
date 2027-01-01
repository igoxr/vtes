module Assistant
  # One question, its answer and the record of how it was produced (AST-53).
  class Question < ApplicationRecord
    belongs_to :conversation, class_name: "Assistant::Conversation"
    belongs_to :user
    # Without the content: pages list questions, only the job reads the text.
    has_one :attachment, -> { select(:id, :question_id, :conversation_id, :filename, :byte_size) }, class_name: "Assistant::Attachment"

    enum :status, { pending: "pending", completed: "completed", failed: "failed" }

    # What an admin reads to diagnose: no question, answer or user is loaded (RSN-10, RSN-12).
    def self.recent_refusals_and_failures(limit = 20)
      failed.or(completed.where("answer ->> 'refusal' = 'true'")).order(created_at: :desc, id: :desc).limit(limit)
            .select(:id, :status, :error_kind, :diagnostic, :provider, :model, :created_at, :started_at, :finished_at,
                    :retrieval_ms, :generation_ms)
    end

    # Only one worker starts it, and only while it still waits.
    def start!
      self.class.pending.where(id:, started_at: nil).update_all(started_at: Time.current) == 1 && reload && true
    end

    # Writes the answer unless the question was deleted or already failed (AST-09).
    def complete!(attributes)
      written = self.class.without_sql_log do
        self.class.pending.where(id:).update_all(**attributes, status: "completed", finished_at: Time.current, updated_at: Time.current)
      end
      broadcast_refresh if written == 1
      written == 1
    end

    # Only the call that moves it out of pending gives the quota back (AST-51).
    def fail!(kind, attributes = {})
      attributes = attributes.merge(diagnostic: diagnosis(kind, attributes[:diagnostic]))
      transaction do
        written = self.class.without_sql_log do
          self.class.pending.where(id:).update_all(**attributes, status: "failed", error_kind: kind.to_s,
                                                   finished_at: Time.current, updated_at: Time.current)
        end
        next false unless written == 1

        Quota.release!(user_id, day)
        true
      end.tap { broadcast_refresh if _1 }
    end

    # The debug SQL log would print the model's text, which may repeat the attached file (ATT-25).
    def self.without_sql_log
      logger = ActiveRecord::Base.logger
      logger ? logger.silence(Logger::INFO) { yield } : yield
    end

    private
      # Where it stopped and under which category (RSN-01, RSN-08).
      def diagnosis(kind, known)
        detail = (known || {}).stringify_keys
        detail["stage"] ||= "queue" if %w[enqueue queue_timeout].include?(kind.to_s)
        detail.merge("category" => Reason.for_failure(kind, detail["code"]))
      end

      def broadcast_refresh
        Turbo::StreamsChannel.broadcast_refresh_to(conversation_id_stream)
      rescue StandardError => error
        # The answer is stored; a reload shows it.
        Rails.logger.warn("assistente: aviso à página falhou (#{error.class})")
      end

      def conversation_id_stream = Assistant::Conversation.new(id: conversation_id)
  end
end
