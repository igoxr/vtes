module Knowledge
  class IndexJob < RunJob
    private
      def work(_submission, &heartbeat)
        Indexing.call(&heartbeat)
      end
  end
end
