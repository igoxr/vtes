class DeckExportsController < ApplicationController
  allow_unauthenticated_access only: :show

  # Public decks export for anyone; a private or missing one is simply not found (DECK-18..20).
  def show
    authenticated?
    deck = Deck.visible_to(Current.user).find(params[:deck_id])
    send_data Deck::TextExport.new(deck).to_s,
              type: "text/plain; charset=utf-8", filename: "#{deck.name.parameterize.presence || "deck-#{deck.id}"}.txt"
  end
end
