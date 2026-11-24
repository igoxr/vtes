class DecksController < ApplicationController
  def index
    @decks = Current.user.decks.includes(deck_cards: :card).order(updated_at: :desc)
  end

  def new
    @deck = Current.user.decks.build
  end

  def create
    @deck = Current.user.decks.build(deck_params)

    if @deck.save
      redirect_to deck_path(@deck)
    else
      render :new, status: :unprocessable_content
    end
  end

  private
    def deck_params
      params.expect(deck: %i[name])
    end
end
