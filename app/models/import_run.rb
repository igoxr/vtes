# One administrative import of an uploaded source: its state, timestamps,
# counts and pt-BR messages. The uploaded file lives in storage_dir under a
# server-generated UUID until the run reaches a terminal state.
class ImportRun < ApplicationRecord
  TOKEN_FORMAT = /\A\h{8}-\h{4}-\h{4}-\h{4}-\h{12}\z/
  Submission = Data.define(:run, :errors) do
    def success? = errors.empty?
  end

  belongs_to :user
  has_many :counts, class_name: "ImportRunCount", dependent: :delete_all

  enum :status, { queued: "queued", running: "running", succeeded: "succeeded", failed: "failed" }

  def self.storage_dir = Pathname(Rails.configuration.x.import_runs_dir)

  def self.recent
    includes(:user, :counts).order(submitted_at: :desc, id: :desc).limit(20)
  end

  def self.submit(user:, upload:)
    token = SecureRandom.uuid
    FileUtils.mkdir_p(storage_dir, mode: 0o700)
    path = storage_dir.join("#{token}.json")
    File.open(path, File::WRONLY | File::CREAT | File::EXCL, 0o600) do |target|
      File.open(upload.tempfile.path, "rb") { |source| IO.copy_stream(source, target) }
    end
    run = create!(user:, file_token: token, status: "queued", submitted_at: Time.current)
    run.update_columns(job_id: Twda::ImportJob.perform_later(run).job_id)
    Submission.new(run:, errors: [])
  end

  def file_path
    raise ArgumentError, "invalid file token" unless TOKEN_FORMAT.match?(file_token.to_s)

    self.class.storage_dir.join("#{file_token}.json")
  end

  def start!
    transition!(from: %w[queued], status: "running", started_at: Time.current)
  end

  def finish!(result)
    transition!(from: %w[running], status: result.success? ? "succeeded" : "failed", finished_at: Time.current,
                messages_text: result.messages.join("\n")) do
      ImportRunCount.insert_all!(result.counts.map { |name, value| { import_run_id: id, name: name.to_s, value: } }) if result.counts.any?
    end
  end

  private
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
