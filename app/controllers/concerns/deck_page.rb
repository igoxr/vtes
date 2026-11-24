# What the deck page renders: sorted lines by section, legality and statistics;
# @owner tells the view whether to show the owner-only controls.
module DeckPage
  private
    def load_deck_page(deck)
      @deck = deck
      @owner = deck.user_id == Current.user&.id
      @lines = deck.lines.sort_by { [ _1.card.name.downcase, _1.card.crypt_group.to_s, _1.card.advanced? ? 1 : 0 ] }
      @crypt_lines, @library_lines = @lines.partition { _1.card.crypt? }
      @legality = Deck::Legality.new(@lines)
      @statistics = Deck::Statistics.new(@lines)
    end
end
