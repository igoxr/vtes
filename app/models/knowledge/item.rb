module Knowledge
  # A passage as its source states it now, before it becomes a Chunk.
  Item = Data.define(:kind, :reference, :source_id, :document_key, :title, :section, :language,
                     :document_version, :collected_at, :content, :metadata) do
    def initialize(document_key: nil, section: nil, document_version: nil, language: "en", metadata: {}, **rest)
      super(document_key:, section:, document_version:, language:, metadata:, **rest)
    end

    def content_hash = Digest::SHA256.hexdigest([ title, content ].join("\n"))
  end
end
