# Copies a TWDA deck into a new private deck of the signed-in user (TWDA-22..24).
# Stateless like the deck import: both actions recalculate the copy from the
# archive; only `create` writes, and never to the TWDA tables.
class TwdaDeckCopiesController < ApplicationController
  before_action :load_copy

  rescue_from ActiveRecord::RecordNotFound, with: :deck_not_found

  def new
  end

  def create
    deck = @copy.create!(Current.user)

    if deck
      redirect_to deck_path(deck), notice: t(".created", lines: @copy.resolved_lines.size, count: @copy.omitted_lines.size)
    else
      render :new, status: :unprocessable_content
    end
  end

  private
    def signal_timeout_path = twda_deck_path(@twda_deck)

    def load_copy
      @twda_deck = Twda::Deck.find_by!(external_id: params[:twda_deck_id])
      @copy = Twda::DeckCopy.new(@twda_deck)
    end

    def deck_not_found
      render "twda_decks/not_found", status: :not_found
    end
end
