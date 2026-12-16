module Twda
  class ImportJob < ApplicationJob
    def perform(run)
      return unless run.start!
      # The message for a missing file would show the internal path.
      return run.fail!(:file_missing) unless run.file_path.file?

      run.finish!(Importer.new(run.file_path.to_s).call)
    rescue StandardError
      # The error itself goes to the log and to Solid Queue's failed executions, not to the run.
      run.fail!(:unexpected_error)
      raise
    end
  end
end
