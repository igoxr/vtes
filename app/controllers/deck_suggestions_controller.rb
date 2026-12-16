class DeckSuggestionsController < ApplicationController
  # Owner only: another user's deck, public or not, is simply not found (SUG-11).
  def show
    @deck = Current.user.decks.find(params[:deck_id])
    @suggestions = Deck::Suggestions.new(@deck, Current.user, params)
    @page = @suggestions.results(page: params[:page])
  end

  # Saves the style preference and shows the panel again with the same filters
  # and page (USA-04, USA-51). The owner is checked before anything is written.
  def update
    deck = Current.user.decks.find(params[:deck_id])
    Current.user.update!(prioritize_style: params[:prioritize_style] == "1")

    filters = Deck::Suggestions.new(deck, Current.user, params).filters
    page = Integer(params[:page].to_s, 10, exception: false)
    filters["page"] = page if page&.positive?
    redirect_to deck_suggestions_path(deck, filters), status: :see_other
  end
end
