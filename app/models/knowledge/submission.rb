module Knowledge
  # What a queued ingestion reads (KNW-08). One per document at a time (KNW-16).
  class Submission < ApplicationRecord
    self.table_name = "knowledge_submissions"

    belongs_to :import_run, class_name: "::ImportRun"

    # Another run is writing the same chunks.
    Busy = Class.new(StandardError)

    # Indexing embeds every document again, so it excludes each ingestion and they
    # exclude it. The lock makes the check and the insert one step.
    def self.claim!(import_run:, document_key:, content: "")
      transaction do
        connection.execute("SELECT pg_advisory_xact_lock(hashtext('knowledge_submissions'))")
        others = document_key == Indexing::KEY ? all : where(document_key: [ document_key, Indexing::KEY ])
        raise Busy if others.exists?

        create!(import_run:, document_key:, content:)
      end
    end
  end
end
