# Text import into an existing deck of the owner (DECK-13..15, DECK-17). The
# preview is stateless: the text and the chosen candidates travel back in the
# form and are parsed again on each request; only confirm writes, and only
# when every line resolves.
class DeckImportsController < ApplicationController
  def new
    @deck = owned_deck
  end

  def create
    @deck = owned_deck
    parse_import

    if @result.success?
      render :preview
    else
      render :new, status: :unprocessable_content
    end
  end

  def confirm
    @deck = owned_deck
    parse_import

    if @result.applicable?
      @deck.replace_lines!(@result.quantities)
      redirect_to deck_path(@deck), notice: t(".applied")
    elsif @result.success?
      render :preview, status: :unprocessable_content
    else
      render :new, status: :unprocessable_content
    end
  end

  private
    def signal_timeout_path = deck_path(@deck)

    # Another user's deck id is simply not found, even for a public deck (DECK-06).
    def owned_deck
      Current.user.decks.find(params[:deck_id])
    end

    def parse_import
      import_params = params.permit(:text, resolutions: {})
      @text = import_params[:text].to_s
      @result = Deck::TextImport.call(@text, resolutions: import_params[:resolutions].to_h)
      @legality = Deck::Legality.new(@result.legality_lines, ruleset: @deck.ruleset)
    end
end
