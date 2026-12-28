module Knowledge
  # What a queued ingestion reads (KNW-08). One per document at a time (KNW-16).
  class Submission < ApplicationRecord
    self.table_name = "knowledge_submissions"

    belongs_to :import_run, class_name: "::ImportRun"
  end
end
