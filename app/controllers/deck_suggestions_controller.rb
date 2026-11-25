class DeckSuggestionsController < ApplicationController
  # Owner only: another user's deck, public or not, is simply not found (SUG-11).
  def show
    deck = Current.user.decks.find(params[:deck_id])
    @suggestions = Deck::Suggestions.new(deck, Current.user, params)
    @page = @suggestions.results(page: params[:page])
  end
end
