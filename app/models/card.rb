class Card < ApplicationRecord
  enum :kind, { crypt: "crypt", library: "library" }

  has_many :card_clans
  has_many :clans, through: :card_clans
  has_many :card_card_types
  has_many :card_types, through: :card_card_types
  has_many :card_artists, -> { order(:position) }
  has_many :artists, -> { order("card_artists.position") }, through: :card_artists
  has_many :card_disciplines
  has_many :disciplines, through: :card_disciplines
  has_many :card_discipline_requirements
  has_many :card_attributes
  has_many :sects, -> { where(category: "sect") }, class_name: "CardAttribute"
  has_many :titles, -> { where(category: "title") }, class_name: "CardAttribute"
  has_many :traits, -> { where(category: "trait") }, class_name: "CardAttribute"
  has_many :printings
  has_many :card_versions
  has_many :card_rulings
  has_many :current_rulings, -> { where(current: true).order(:id) }, class_name: "CardRuling"
  has_many :card_translations
  has_many :deck_cards
  has_many :precon_cards

  # Not retired by an import (SRC-04, SRC-09).
  scope :active, -> { where(retired_at: nil) }

  validates :name, :card_type, presence: true

  # Everything the card page shows, loaded up front.
  scope :detailed, -> {
    includes(:clans, :card_attributes, card_disciplines: :discipline, card_discipline_requirements: :discipline,
             card_artists: :artist, current_rulings: [ :source, :references ], printings: [ { card_set: :precons }, :printing_segments ], precon_cards: { precon: :card_set })
  }

  def to_param
    "#{id}-#{name.parameterize}"
  end
end
