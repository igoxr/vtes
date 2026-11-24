class DeckCardsController < ApplicationController
  def create
    deck = Current.user.decks.find(deck_card_params[:deck_id])
    card = Card.find(deck_card_params[:card_id])
    @deck_card = DeckCard.add(deck:, card:, quantity: deck_card_params[:quantity])

    if @deck_card.errors.empty?
      redirect_to deck_path(deck), notice: t(".added")
    else
      @card = Card.detailed.find(card.id)
      render "cards/show", status: :unprocessable_content
    end
  end

  private
    # Another user's deck id is simply not found: nothing about it is revealed (DECK-06).
    def deck_card_params
      params.expect(deck_card: %i[deck_id card_id quantity])
    end
end
