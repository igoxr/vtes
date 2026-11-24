class DecksController < ApplicationController
  def index
    @decks = Current.user.decks.includes(deck_cards: :card).order(updated_at: :desc)
  end

  def show
    @deck = Current.user.decks.find(params[:id])
    @lines = @deck.lines.sort_by { [ _1.card.name.downcase, _1.card.crypt_group.to_s, _1.card.advanced? ? 1 : 0 ] }
    @crypt_lines, @library_lines = @lines.partition { _1.card.crypt? }
    @legality = Deck::Legality.new(@lines)
    @statistics = Deck::Statistics.new(@lines)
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
