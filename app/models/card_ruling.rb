# One ruling of a card (SRC-07). The source gives it no ID, so it is identified
# by what it says: a changed one is a new row and the old one stops being current
# (SRC-03, SRC-16). Rows are never deleted or rewritten.
class CardRuling < ApplicationRecord
  belongs_to :card
  belongs_to :source
  has_many :references, -> { order(:position) }, class_name: "CardRulingReference"

  # `rulings`: every ruling of the file, as {card_id:, group_name:, text:, references: [{label:, url:}]}.
  def self.sync!(rulings, source:, now:)
    incoming = rulings.index_by { [ _1[:card_id], Sources::Provenance.digest(_1.except(:card_id)) ] }
    current = where(current: true).pluck(:card_id, :content_hash, :id).to_h { |card_id, hash, id| [ [ card_id, hash ], id ] }
    where(id: current.except(*incoming.keys).values).update_all(current: false)

    added = incoming.except(*current.keys)
    return if added.empty?

    rows = added.map do |(card_id, content_hash), ruling|
      { card_id:, source_id: source.id, external_id: "#{card_id}:#{content_hash}", content_hash:, collected_at: now,
        language: "en", version: 1, group_name: ruling[:group_name], text: ruling[:text], current: true }
    end
    ids = insert_all!(rows, returning: %i[id card_id content_hash]).to_h do |row|
      [ row.values_at("card_id", "content_hash"), row["id"] ]
    end
    references = added.flat_map do |key, ruling|
      ruling[:references].map.with_index(1) { |reference, position| { card_ruling_id: ids.fetch(key), position:, **reference } }
    end
    CardRulingReference.insert_all!(references) if references.any?
  end
end
