# A throwaway source folder with synthetic files, and a provider that counts
# what reaches it (ING-34: no network).
module KnowledgeFolderHelper
  class Counting < Ai::Embeddings::Fake
    attr_reader :texts, :batches
    attr_accessor :model_name, :fail_after, :on_batch

    def initialize
      super(Knowledge::Settings.current)
      @texts = []
      @batches = 0
    end

    def model = model_name || super

    def embed_documents(batch)
      raise Ai::Embeddings::Error, "down" if fail_after && @texts.size >= fail_after

      @texts.concat(batch)
      @batches += 1
      on_batch&.call
      super
    end
  end

  GUIDE = <<~MD
    # Invented guide

    ## 1. Bleeding

    <!-- p. 3 -->
    Bleed the prey early and often. [Codex]
  MD

  def self.included(base)
    base.setup do
      @sources_dir = Dir.mktmpdir
      @sources_env = ENV["KNOWLEDGE_SOURCES_DIR"]
      ENV["KNOWLEDGE_SOURCES_DIR"] = @sources_dir
      @adapter = Counting.new
      adapter = @adapter
      @original_current = Ai::Embeddings.method(:current)
      Ai::Embeddings.define_singleton_method(:current) { |**| adapter }
    end
    base.teardown do
      Ai::Embeddings.define_singleton_method(:current, @original_current)
      ENV["KNOWLEDGE_SOURCES_DIR"] = @sources_env
      FileUtils.remove_entry(@sources_dir)
    end
  end

  def write_source(path, content)
    File.join(@sources_dir, path).tap do |file|
      FileUtils.mkdir_p(File.dirname(file))
      File.binwrite(file, content)
    end
  end

  def entry(id: "guide", **attributes)
    { id:, path: "guides/#{id}.md", title: "Invented guide", author: "Somebody", year: 2020, language: "pt-BR",
      category: "strategy_guide", authority: "community" }.merge(attributes).compact.transform_keys(&:to_s)
  end

  def write_manifest(*entries)
    write_source("manifest.yml", { "sources" => entries }.to_yaml)
  end

  def add_guide(id = "guide", content = GUIDE, **attributes)
    write_source("guides/#{id}.md", content)
    entry(id:, **attributes)
  end

  def routine(**options) = Knowledge::Routine.new(trigger: "scheduled", chained: true, **options).call

  def published(key = "guide") = Knowledge::Chunk.current.where(document_key: key).order(:id)
end
