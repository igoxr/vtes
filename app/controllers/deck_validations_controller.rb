# The owner's "Revalidar" (FMT-18). Another user's deck is not found (FMT-21).
class DeckValidationsController < ApplicationController
  def create
    deck = Current.user.decks.find(params[:deck_id])
    deck.with_lock { deck.judged_content_changed! }
    redirect_to deck_path(deck), notice: t(".revalidated")
  end
end
