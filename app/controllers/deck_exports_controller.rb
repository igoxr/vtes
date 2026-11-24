class DeckExportsController < ApplicationController
  # Owner only for now; another user's deck id is simply not found (DECK-06).
  def show
    deck = Current.user.decks.find(params[:deck_id])
    send_data Deck::TextExport.new(deck).to_s,
              type: "text/plain; charset=utf-8", filename: "#{deck.name.parameterize.presence || "deck-#{deck.id}"}.txt"
  end
end
