class DeckCardsController < ApplicationController
  include DeckPage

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

  def update
    deck = owned_deck
    line = deck.deck_cards.find(params[:id])

    if line.update(params.expect(deck_card: %i[quantity]))
      redirect_to deck_path(deck, **list_params), notice: t(".updated")
    else
      @line_errors = line.errors.full_messages
      load_deck_page(deck, type: params[:type].to_s)
      render "decks/show", status: :unprocessable_content
    end
  end

  def destroy
    deck = owned_deck
    deck.deck_cards.find(params[:id]).destroy!
    redirect_to deck_path(deck, **list_params), notice: t(".destroyed")
  end

  private
    def signal_timeout_path
      return card_path(Card.find(deck_card_params[:card_id])) if action_name == "create"

      deck_path(owned_deck, **list_params)
    end

    def owned_deck
      Current.user.decks.find(params[:deck_id])
    end

    # Another user's deck id is simply not found: nothing about it is revealed (DECK-06).
    def deck_card_params
      params.expect(deck_card: %i[deck_id card_id quantity])
    end
end
