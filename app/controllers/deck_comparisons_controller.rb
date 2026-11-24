class DeckComparisonsController < ApplicationController
  # The deck may be someone else's public one, but the collection compared is
  # always the signed-in user's own (DECK-21, DECK-23). A private deck of another
  # user is simply not found (DECK-20).
  def show
    @deck = Deck.visible_to(Current.user).find(params[:deck_id])
    comparison = Deck::CollectionComparison.new(@deck, Current.user)
    @rows_by_section = comparison.rows.group_by(&:section)
    @totals = comparison.totals
  end
end
