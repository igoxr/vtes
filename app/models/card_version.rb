# One published text of a card (SRC-02, SRC-03). Rows are only inserted; the
# sole update is `current` turning false.
class CardVersion < ApplicationRecord
  CONTENT = %i[name aka card_type text flavor_text].freeze

  belongs_to :card
  belongs_to :source

  # Cards imported before versioning keep what they hold now as version 1, so the
  # next upsert cannot overwrite a text nobody saved.
  def self.baseline!(source)
    cards = Card.where.not(id: select(:card_id)).pluck(:id, :updated_at, *CONTENT)
    rows = cards.map do |id, updated_at, *values|
      row(source, id, CONTENT.zip(values).to_h, version: 1, collected_at: updated_at)
    end
    insert_all!(rows) if rows.any?
  end

  # A new current version for every new card and every changed text (SRC-03, SRC-05).
  def self.record!(cards, source:, now:)
    current = where(current: true).pluck(:card_id, :content_hash, :version).to_h { |id, *stored| [ id, stored ] }
    rows = cards.filter_map do |card|
      stored_hash, version = current[card[:id]]
      new_row = row(source, card[:id], card.slice(*CONTENT), version: version.to_i + 1, collected_at: now)
      new_row unless new_row[:content_hash] == stored_hash
    end
    return if rows.empty?

    where(card_id: rows.map { _1[:card_id] }, current: true).update_all(current: false)
    insert_all!(rows)
  end

  def self.row(source, card_id, content, version:, collected_at:)
    { card_id:, source_id: source.id, external_id: card_id.to_s, content_hash: Sources::Provenance.digest(content),
      collected_at:, language: "en", version:, current: true, **content }
  end
  private_class_method :row
end
