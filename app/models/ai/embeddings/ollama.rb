require "net/http"

module Ai
  module Embeddings
    # The local Ollama (AD-071): the one configured model, whoever asks (LLM-06).
    class Ollama
      # Qwen embedding models expect the task on the query side only.
      QUERY_INSTRUCTION = "Instruct: Given a web search query, retrieve relevant passages that answer the query\nQuery:".freeze

      def initialize(settings, transport: nil)
        @settings = settings
        @transport = transport || method(:post)
      end

      def model = @settings.embedding_model
      def dimensions = @settings.embedding_dimensions

      def embed_documents(texts)
        embed(texts, timeout: @settings.embedding_index_timeout_seconds)
      end

      def embed_query(text)
        embed([ "#{QUERY_INSTRUCTION}#{text}" ], timeout: @settings.embedding_query_timeout_seconds).first
      end

      private
        def embed(texts, timeout:)
          body = @transport.call(URI.join("#{@settings.ollama_url.chomp("/")}/", "api/embed"),
                                 { model:, input: texts, dimensions:, truncate: true }.to_json, timeout)
          vectors = JSON.parse(body)["embeddings"]
          unless vectors.is_a?(Array) && vectors.size == texts.size && vectors.all? { _1.is_a?(Array) && _1.size == dimensions }
            raise Error, "resposta sem #{texts.size} vetores de #{dimensions} dimensões"
          end

          vectors
        rescue JSON::ParserError, IOError, SystemCallError, SocketError, Timeout::Error, Net::ProtocolError,
               OpenSSL::SSL::SSLError, URI::Error => error
          raise Error, "#{error.class}: #{error.message}"
        end

        def post(uri, json, timeout)
          response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https",
                                     open_timeout: timeout, read_timeout: timeout, write_timeout: timeout) do |http|
            http.post(uri.request_uri, json, "Content-Type" => "application/json")
          end
          raise Error, "Ollama respondeu #{response.code}" unless response.is_a?(Net::HTTPSuccess)

          response.body
        end
    end
  end
end
