# What the deck page renders: sorted lines by section, legality and statistics.
module DeckPage
  private
    def load_deck_page(deck)
      @deck = deck
      @lines = deck.lines.sort_by { [ _1.card.name.downcase, _1.card.crypt_group.to_s, _1.card.advanced? ? 1 : 0 ] }
      @crypt_lines, @library_lines = @lines.partition { _1.card.crypt? }
      @legality = Deck::Legality.new(@lines)
      @statistics = Deck::Statistics.new(@lines)
    end
end
