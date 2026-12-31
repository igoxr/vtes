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
      redirect_to return_path(deck, line), notice: t(".updated")
    elsif params[:chat].present?
      # From the assistant's panel the error comes back on the conversation (LY3-22).
      redirect_to return_path(deck, line), alert: line.errors.full_messages.to_sentence
    else
      @line_errors = line.errors.full_messages
      load_deck_page(deck, type: params[:type].to_s)
      render "decks/show", status: :unprocessable_content
    end
  end

  def destroy
    deck = owned_deck
    deck.deck_cards.find(params[:id]).destroy!
    redirect_to return_path(deck), notice: t(".destroyed")
  end

  private
    # The deck's page, or the assistant's screen when the change came from its panel: only an id
    # travels, so nothing sent by the browser is followed as an address.
    def return_path(deck, line = nil)
      return deck_path(deck, **list_params) if params[:chat].blank?

      extra = { panel: "deck", tab: "deck", highlight: line&.card_id }.compact
      conversation = Assistant::Conversation.where(user: Current.user).find_by(id: params[:chat])
      conversation ? assistant_conversation_path(conversation, **extra) : assistant_path(deck_id: deck.id, **extra)
    end

    def signal_timeout_path
      return card_path(Card.find(deck_card_params[:card_id])) if action_name == "create"

      return_path(owned_deck)
    end

    def owned_deck
      Current.user.decks.find(params[:deck_id])
    end

    # Another user's deck id is simply not found: nothing about it is revealed (DECK-06).
    def deck_card_params
      params.expect(deck_card: %i[deck_id card_id quantity])
    end
end
