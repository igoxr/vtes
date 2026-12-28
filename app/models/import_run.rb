# One administrative import of an uploaded source: its state, timestamps,
# counts and pt-BR messages. The uploaded file lives in storage_dir under a
# server-generated UUID until the run reaches a terminal state.
class ImportRun < ApplicationRecord
  TOKEN_FORMAT = /\A\h{8}-\h{4}-\h{4}-\h{4}-\h{12}\z/
  # A queued or running run older than this has no job left to close it.
  STALE_AFTER = 30.minutes
  Submission = Data.define(:run, :errors) do
    def success? = errors.empty?
  end

  belongs_to :user, optional: true
  belongs_to :source, optional: true
  has_many :counts, class_name: "ImportRunCount", dependent: :delete_all

  enum :status, { queued: "queued", running: "running", succeeded: "succeeded", failed: "failed", skipped: "skipped" }
  enum :trigger, { upload: "upload", cli: "cli", scheduled: "scheduled" }

  def self.storage_dir = Pathname(Rails.configuration.x.import_runs_dir)

  def self.recent
    includes(:user, :source, :counts).order(submitted_at: :desc, id: :desc).limit(20)
  end

  # Records a command line or scheduled import: the block imports the file at `path`
  # and returns its result. Not one transaction, so the run survives a rollback.
  def self.track(source:, trigger:, path:, user: nil)
    now = Time.current
    run = create!(source: Source.fetch(source), trigger:, user:, status: "running", file_hash: digest(path),
                  submitted_at: now, started_at: now)
    begin
      run.finish!(yield)
    rescue StandardError
      run.fail!(:unexpected_source_error)
      raise
    end
    run
  end

  # A run that ended without an import: the download failed, or nothing changed.
  def self.record!(source:, trigger:, status:, message:, file_hash: nil)
    now = Time.current
    create!(source: Source.fetch(source), trigger:, status:, messages_text: message, file_hash:,
            submitted_at: now, started_at: now, finished_at: now)
  end

  # A missing file has no hash; the importer is who reports it.
  def self.digest(path)
    Digest::SHA256.file(path).hexdigest if File.file?(path)
  end

  # Validates the upload synchronously (nothing is stored on rejection), copies it
  # under a server-generated name and enqueues the import. `original_filename` is
  # never used: the validation reads the Rack tempfile.
  # Hard worker death leaves no job to finish the run: close it as interrupted.
  def self.fail_stale!(now: Time.current)
    cutoff = now - STALE_AFTER
    # A knowledge run lasts hours: its submission is touched after every batch.
    alive = Knowledge::Submission.where(updated_at: cutoff..).select(:import_run_id)
    stale = where(status: "queued", submitted_at: ...cutoff).or(where(status: "running", started_at: ...cutoff))
      .where.not(id: alive)
    stale.find_each.count { |run| run.fail!(:interrupted) }
  end

  def self.submit(user:, upload:)
    tempfile = upload.tempfile if upload.respond_to?(:tempfile)
    return rejected(I18n.t("import_runs.problems.file_required")) unless tempfile

    source = Twda::Source.read(tempfile.path)
    return rejected(*Twda::ImportResult.failure(source.errors, source.warnings).messages.drop(1)) unless source.success?

    run = create_with_file!(user, tempfile.path)
    begin
      run.update_columns(job_id: Twda::ImportJob.perform_later(run).job_id)
    rescue StandardError => error
      Rails.logger.error("ImportRun #{run.id} was not enqueued: #{error.class}")
      run.fail!(:enqueue_failed)
      return rejected(I18n.t("import_runs.problems.enqueue_failed"))
    end
    Submission.new(run:, errors: [])
  end

  def self.rejected(*errors) = Submission.new(run: nil, errors:)

  def self.create_with_file!(user, source_path)
    token = SecureRandom.uuid
    FileUtils.mkdir_p(storage_dir, mode: 0o700)
    path = storage_dir.join("#{token}.json")
    File.open(path, File::WRONLY | File::CREAT | File::EXCL, 0o600) do |target|
      File.open(source_path, "rb") { |source| IO.copy_stream(source, target) }
    end
    create!(user:, source: Source.fetch("krcg_twda"), file_hash: digest(path), file_token: token, status: "queued",
            submitted_at: Time.current)
  rescue StandardError
    File.delete(path) if path && File.exist?(path)
    raise
  end
  private_class_method :rejected, :create_with_file!

  def file_path
    raise ArgumentError, "invalid file token" unless TOKEN_FORMAT.match?(file_token.to_s)

    self.class.storage_dir.join("#{file_token}.json")
  end

  def start!
    # `running` is accepted for the redelivery of a job after a graceful worker stop.
    transition!(from: %w[queued running], status: "running", started_at: Time.current)
  end

  def finish!(result)
    finished = transition!(from: %w[running], status: result.success? ? "succeeded" : "failed", finished_at: Time.current,
                           messages_text: result.full_messages.join("\n")) do
      ImportRunCount.insert_all!(result.counts.map { |name, value| { import_run_id: id, name: name.to_s, value: } }) if result.counts.any?
    end
    delete_file if finished
    finished
  end

  def fail!(problem_key)
    failed = transition!(from: %w[queued running], status: "failed", finished_at: Time.current,
                         messages_text: I18n.t("import_runs.problems.#{problem_key}"))
    delete_file if failed
    failed
  end

  # A knowledge run that used up its time: what it embedded waits for the next one.
  def pause!
    paused = transition!(from: %w[running], status: "skipped", finished_at: Time.current,
                         messages_text: I18n.t("import_runs.paused"))
    delete_file if paused
    paused
  end

  private
    # Called only after a terminal transition has committed, never from an ensure:
    # a redelivered job still needs the file.
    def delete_file
      Knowledge::Submission.where(import_run_id: id).delete_all
      File.delete(file_path) if file_token
    rescue Errno::ENOENT
      nil
    end

    # Conditional UPDATE: only a run still in one of the `from` states moves.
    def transition!(from:, **attributes)
      moved = self.class.transaction do
        updated = self.class.where(id:, status: from).update_all(attributes.merge(updated_at: Time.current)) == 1
        yield if updated && block_given?
        updated
      end
      reload if moved
      moved
    end
end
