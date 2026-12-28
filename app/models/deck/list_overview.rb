class Deck
  # The figures of the /decks header (LAY-15), over decks already loaded with their lines and
  # cards. An average counts only the decks with at least one card in that section (Q25) and is
  # nil when none has one.
  class ListOverview
    attr_reader :ruleset, :banlist

    def initialize(decks)
      @decks = decks.to_a
      @ruleset = Format.default&.current_ruleset
      @banlist = Banlist.current
      @legalities = @decks.map { Deck::Legality.new(_1.deck_cards, ruleset:, banlist:) }
    end

    def total = @decks.size
    def public_count = @decks.count(&:public?)
    def legal_count = @legalities.count(&:legal?)
    def crypt_average = average(@legalities.map(&:crypt_total))
    def library_average = average(@legalities.map(&:library_total))

    private
      def average(totals)
        filled = totals.select(&:positive?)
        filled.sum.to_f / filled.size if filled.any?
      end
  end
end
