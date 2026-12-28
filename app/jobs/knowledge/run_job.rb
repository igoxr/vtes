module Knowledge
  # The life of an indexing run: start, work, then succeeded or failed. The
  # submission's updated_at is the heartbeat that keeps a long run from being
  # taken as interrupted.
  class RunJob < ApplicationJob
    def perform(run)
      return unless run.queued?

      run.start!
      submission = Submission.find_by(import_run_id: run.id)
      return run.fail!(:file_missing) unless submission

      counts = work(submission) { submission.touch }
      run.finish!(Result.new(counts:))
    rescue Ingestion::Refused => error
      run.fail!(error.problem)
    rescue Ai::Embeddings::Error => error
      Rails.logger.error("ImportRun #{run.id}: #{error.message}")
      run.fail!(:knowledge_embedding_failed)
    rescue StandardError
      run.fail!(:unexpected_source_error)
      raise
    end
  end
end
