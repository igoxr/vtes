module Knowledge
  # One retrievable passage. A published row is never rewritten: new text or a new
  # embedding model is a new row, staged as pending until the whole set is ready.
  class Chunk < ApplicationRecord
    self.table_name = "knowledge_chunks"

    belongs_to :source, class_name: "::Source"

    has_neighbors :embedding

    enum :kind, { document: "document", card: "card", ruling: "ruling", twda_deck: "twda_deck" }

    scope :current, -> { where(current: true) }
    scope :pending, -> { where(pending: true) }
    scope :embedded_with, ->(model, dimensions) { where(embedding_model: model, embedding_dimensions: dimensions) }
  end
end
