module Knowledge
  class IngestJob < RunJob
    private
      def work(submission, &heartbeat)
        ingestion = Ingestion.new(submission.document_key)
        Sync.new.call(Ingestion.scope(submission.document_key), ingestion.items(submission.content), &heartbeat)
      end
  end
end
