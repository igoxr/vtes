module Sources
  # Content hashes and versions of imported items (SRC-02, SRC-05).
  module Provenance
    def self.digest(content)
      Digest::SHA256.hexdigest(JSON.generate(sorted(content)))
    end

    # The provenance columns of an item without history. `previous` maps
    # external_id => [content_hash, version, collected_at] of the stored rows;
    # an unchanged item keeps its version and collection date.
    def self.columns(previous, source:, external_id:, content:, now:)
      content_hash = digest(content)
      stored_hash, version, collected_at = previous[external_id]
      version, collected_at = version.to_i + 1, now unless stored_hash == content_hash

      { source_id: source.id, external_id:, content_hash:, collected_at:, language: "en", version: }
    end

    def self.sorted(value)
      case value
      when Hash then value.to_h { |key, item| [ key.to_s, sorted(item) ] }.sort.to_h
      when Array then value.map { sorted(_1) }
      else value
      end
    end
    private_class_method :sorted
  end
end
