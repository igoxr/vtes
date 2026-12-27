# One published translation of a card (SRC-07); stored, not shown. Rows are only
# inserted; the sole update is `current` turning false (SRC-03, SRC-16).
class CardTranslation < ApplicationRecord
  CONTENT = %i[name text flavor_text].freeze

  belongs_to :card
  belongs_to :source

  # `translations`: every translation of the file, as {card_id:, language:, **CONTENT}.
  def self.sync!(translations, source:, now:)
    current = where(current: true).pluck(:card_id, :language, :content_hash, :id)
                                  .to_h { |card_id, language, *stored| [ [ card_id, language ], stored ] }
    versions = group(:card_id, :language).maximum(:version)

    kept = []
    rows = translations.filter_map do |translation|
      key = translation.values_at(:card_id, :language)
      content_hash = Sources::Provenance.digest(translation.slice(*CONTENT))
      stored_hash, id = current[key]
      next kept << id && nil if stored_hash == content_hash

      { source_id: source.id, external_id: translation[:card_id].to_s, content_hash:, collected_at: now,
        version: versions[key].to_i + 1, current: true, **translation }
    end

    where(id: current.values.map(&:last) - kept).update_all(current: false)
    insert_all!(rows) if rows.any?
  end
end
