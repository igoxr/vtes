module Knowledge
  # The async adapter lives in the process, so a rake task would exit before the
  # job ran: there the job runs inline.
  def self.enqueue(job, run)
    return job.perform_now(run) if ActiveJob::Base.queue_adapter.is_a?(ActiveJob::QueueAdapters::AsyncAdapter)

    run.update_columns(job_id: job.perform_later(run).job_id)
  rescue StandardError => error
    raise unless run.reload.queued?

    Rails.logger.error("ImportRun #{run.id} was not enqueued: #{error.class}")
    run.fail!(:enqueue_failed)
  end
end
