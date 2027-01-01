module Assistant
  # A passage or a datum of the deck that the model received, by the id it was
  # given. The level comes from the source's record, never from the model (AST-14).
  Evidence = Data.define(:id, :level, :source, :version, :section, :title, :url, :passage) do
    def self.from_hit(id, hit)
      chunk = hit.chunk
      url = hit.citation[:url].presence || chunk.source.url.presence
      new(id:, level: chunk.source.reliability_level, source: chunk.source.name,
          version: chunk.document_version.presence || "v#{chunk.version}", section: chunk.section, title: chunk.title,
          url: (url if url.to_s.match?(%r{\Ahttps?://})), passage: chunk.content)
    end

    # A line of the file must not pass for a passage of the base or of the deck.
    LABEL = /\[\s*([SDA]\d+)\s*\]/i

    def self.attachment(excerpt)
      new(id: excerpt.id, level: "anexo", source: nil, version: nil, section: nil, title: nil, url: nil,
          passage: excerpt.text.gsub(LABEL, '(\1)'))
    end

    def self.deck_datum(id, text)
      new(id:, level: nil, source: nil, version: nil, section: nil, title: nil, url: nil, passage: text)
    end

    def deck? = level.nil?
    def attachment? = level == "anexo"
    def official? = Retrieval::HybridSearch::OFFICIAL_LEVELS.include?(level)
  end
end
