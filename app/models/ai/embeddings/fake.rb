module Ai
  module Embeddings
    # Deterministic and offline (VIN-02): a hashed bag of words, so texts that
    # share words are close.
    class Fake
      DIMENSIONS = 64

      def initialize(settings) = @settings = settings

      def model = "fake"
      def dimensions = DIMENSIONS
      def embed_documents(texts) = texts.map { vector(_1) }
      def embed_query(text) = vector(text)

      private
        def vector(text)
          values = Array.new(DIMENSIONS, 0.0)
          text.downcase.scan(/[[:alnum:]]+/) { values[Zlib.crc32(_1) % DIMENSIONS] += 1.0 }
          norm = Math.sqrt(values.sum { _1 * _1 })
          norm.zero? ? values.tap { _1[0] = 1.0 } : values.map { _1 / norm }
        end
    end
  end
end
