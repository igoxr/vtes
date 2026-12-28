module Ai
  # Every embedding goes through one of these adapters, chosen by configuration
  # (VIN-01). Each answers model, dimensions, embed_documents and embed_query.
  module Embeddings
    class Error < StandardError; end

    ADAPTERS = { ollama: "Ai::Embeddings::Ollama", fake: "Ai::Embeddings::Fake" }.freeze

    def self.current(settings: Knowledge::Settings.current)
      ADAPTERS.fetch(Rails.configuration.x.ai.embeddings).constantize.new(settings)
    end
  end
end
