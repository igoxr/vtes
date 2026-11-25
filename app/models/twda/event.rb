module Twda
  class Event < ApplicationRecord
    SEPARATOR = "\u001F"

    belongs_to :country, class_name: "Twda::Country", foreign_key: :country_id, optional: true, inverse_of: :events
    has_many :decks, class_name: "Twda::Deck", foreign_key: :twda_event_id, inverse_of: :event, dependent: :restrict_with_exception

    validates :identity_key, :name, :date, presence: true

    # AD-013: event identity is the whole composite, never the URL alone (nine
    # real URLs are shared by distinct events). Empty URL is absent; texts are
    # compared without case, accents or repeated blanks.
    def self.identity_key_for(url:, name:, date:, place:, country_code:)
      [ url.presence, name, date.to_date.iso8601, place, country_code ].map { |part|
        part.nil? ? "" : I18n.transliterate(part.to_s).downcase.squish
      }.join(SEPARATOR)
    end
  end
end
