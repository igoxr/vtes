class Deck
  # A user deck's automatic strategy, from the lines stored in the database
  # (STRAT-25, STRAT-27). Only a structurally legal deck with no banned card,
  # under the current list, is classified; any other is marked ineligible
  # without calling the classifier, which hides its category and suspends a
  # manual correction until it is eligible again.
  class StrategyClassification
    def initialize(deck)
      @deck = deck
    end

    def call
      eligible = eligible?
      @deck.update_columns(strategy_state: eligible ? "classified" : "ineligible", auto_strategy_id: (classify if eligible))
      self
    end

    # Legal covers the banned and the retired cards (FMT-23, FMT-26).
    def eligible? = legality.legal?

    # Why the deck is not eligible, in pt-BR: the legality errors, then the
    # banned cards by name (P5).
    def problems
      names = banned_cards.map(&:name).uniq.sort
      legality.messages(except: :banned_card) + (names.any? ? [ I18n.t("decks.strategy.banned", names: names.join(", ")) ] : [])
    end

    # Without a banlist nothing is classified: it raises (FMT-28).
    def legality = @legality ||= Deck::Legality.new(lines, ruleset: @deck.ruleset, banlist:)

    def banned_cards = lines.map(&:card).select { banlist.active_years.key?(_1.id) }

    private
      def banlist = @banlist ||= Banlist.current!

      def lines = @lines ||= DeckCard.where(deck_id: @deck.id).includes(:card).to_a

      def classify
        facts = Strategy::CardFacts.load(lines.map(&:card_id))
        evidence = Strategy::Evidence.new(lines: lines.map { [ _1.card_id, _1.card.kind, _1.quantity ] }, facts:)
        Strategy::Classifier.new(Strategy::Config.load).call(evidence)&.id
      end
  end
end
