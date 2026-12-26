module Twda
  class Deck < ApplicationRecord
    belongs_to :event, class_name: "Twda::Event", foreign_key: :twda_event_id, inverse_of: :decks
    has_many :deck_cards, -> { order(:position) }, class_name: "Twda::DeckCard", foreign_key: :twda_deck_id,
                          inverse_of: :deck, dependent: :delete_all
    has_many :archetype_disciplines, class_name: "Twda::ArchetypeDiscipline", foreign_key: :twda_deck_id,
                                     inverse_of: :deck, dependent: :delete_all
    belongs_to :auto_strategy, class_name: "::Strategy", optional: true
    belongs_to :source, class_name: "::Source", optional: true
    # No `dependent`: the correction stays when the importer prunes the deck (STRAT-12).
    has_one :strategy_correction, class_name: "Twda::StrategyCorrection", primary_key: :external_id, foreign_key: :external_id,
                                  inverse_of: false

    # The effective strategy of a deck as one SQL expression, for the WHERE of
    # a filter (an alias from the SELECT is not visible there): the correction
    # when there is one, else the automatic value.
    EFFECTIVE_STRATEGY_SQL = "CASE WHEN twda_strategy_corrections.id IS NOT NULL THEN twda_strategy_corrections.strategy_id " \
                             "ELSE twda_decks.auto_strategy_id END".freeze

    # Only the join, without a select: safe for counts.
    scope :with_strategy_correction, lambda {
      joins("LEFT JOIN twda_strategy_corrections ON twda_strategy_corrections.external_id = twda_decks.external_id")
    }

    # Loads records with `effective_strategy_id` and `strategy_corrected` (the
    # list, I6/I7 analysis, STRAT-07); counts use a relation without this select.
    scope :with_effective_strategy, lambda {
      with_strategy_correction.select("twda_decks.*", "#{EFFECTIVE_STRATEGY_SQL} AS effective_strategy_id",
                                      "(twda_strategy_corrections.id IS NOT NULL) AS strategy_corrected")
    }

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
    # A deactivated strategy stays effective until the deck is reclassified or
    # the correction changes (P6).
    def effective_strategy = strategy_corrected? ? strategy_correction.strategy : auto_strategy

    def effective_strategy_id
      return self[:effective_strategy_id] if has_attribute?(:effective_strategy_id)

      strategy_corrected? ? strategy_correction.strategy_id : auto_strategy_id
    end

    def strategy_corrected? = has_attribute?(:strategy_corrected) ? self[:strategy_corrected] : strategy_correction.present?
  end
end
