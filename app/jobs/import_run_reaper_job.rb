# Recurring (production): closes runs that no job will finish.
class ImportRunReaperJob < ApplicationJob
  def perform
    ImportRun.fail_stale!
  end
end
