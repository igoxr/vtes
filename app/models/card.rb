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

  validates :name, :card_type, presence: true

  def to_param
    "#{id}-#{name.parameterize}"
  end
end
