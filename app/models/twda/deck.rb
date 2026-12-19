module Twda
  class Deck < ApplicationRecord
    belongs_to :event, class_name: "Twda::Event", foreign_key: :twda_event_id, inverse_of: :decks
    has_many :deck_cards, -> { order(:position) }, class_name: "Twda::DeckCard", foreign_key: :twda_deck_id,
                          inverse_of: :deck, dependent: :delete_all
    has_many :archetype_disciplines, class_name: "Twda::ArchetypeDiscipline", foreign_key: :twda_deck_id,
                                     inverse_of: :deck, dependent: :delete_all
    belongs_to :auto_strategy, class_name: "::Strategy", optional: true

    # The effective strategy of a deck as one SQL expression, for the WHERE of
    # a filter (an alias from the SELECT is not visible there).
    EFFECTIVE_STRATEGY_SQL = "twda_decks.auto_strategy_id".freeze

    # Loads records with `effective_strategy_id` (the list, I6/I7 analysis,
    # STRAT-07); counts use a relation without this select.
    scope :with_effective_strategy, -> { select("twda_decks.*", "#{EFFECTIVE_STRATEGY_SQL} AS effective_strategy_id") }

    validates :external_id, presence: true
    validates :name, exclusion: { in: [ nil ] }

    # Public URLs use the source key, stable across reimports.
    def to_param = external_id

    # D1: an empty title is valid and shown with a pt-BR fallback.
    def display_name
      return name if name.present?

      player.present? ? I18n.t("twda.decks.untitled", player:) : I18n.t("twda.decks.untitled_anonymous")
    end

    def score? = score_round_gw.present?

    # The category shown and analysed, kept apart from the clan-and-discipline
    # archetype (STRAT-04); nil is "Sem estratégia definida".
    def effective_strategy = auto_strategy

    def effective_strategy_id = has_attribute?(:effective_strategy_id) ? self[:effective_strategy_id] : auto_strategy_id
  end
end
