class Deck
  # The figures of the /decks header (LAY-15), over decks already loaded with their lines and
  # cards. An average counts only the decks with at least one card in that section (Q25) and is
  # nil when none has one.
  class ListOverview
    attr_reader :ruleset

    def initialize(decks)
      @decks = decks.to_a
      @ruleset = Format.default&.current_ruleset
      banlist = Banlist.current
      rulesets = Format::Ruleset.where(current: true).index_by(&:format_id)
      @legalities = @decks.to_h do |deck|
        judged_by = deck.format_id ? rulesets[deck.format_id] : ruleset
        [ deck.id, Deck::Legality.new(deck.deck_cards, ruleset: judged_by, banlist:) ]
      end
    end

    def legality(deck) = @legalities.fetch(deck.id)

    def total = @decks.size
    def public_count = @decks.count(&:public?)
    def legal_count = @legalities.values.count(&:legal?)
    def crypt_average = average(@legalities.values.map(&:crypt_total))
    def library_average = average(@legalities.values.map(&:library_total))

    private
      def average(totals)
        filled = totals.select(&:positive?)
        filled.sum.to_f / filled.size if filled.any?
      end
  end
end
