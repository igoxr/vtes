# Text import into an existing deck of the owner (DECK-13..15). The preview is
# stateless: the text travels back in the form and is parsed again on each
# request, so nothing is written until the import is confirmed.
class DeckImportsController < ApplicationController
  def new
    @deck = owned_deck
  end

  def create
    @deck = owned_deck
    @text = import_params[:text].to_s
    @result = Deck::TextImport.call(@text, resolutions: import_params[:resolutions].to_h)

    if @result.success?
      @legality = Deck::Legality.new(@result.preview_lines)
      render :preview
    else
      render :new, status: :unprocessable_content
    end
  end

  private
    # Another user's deck id is simply not found, even for a public deck (DECK-06).
    def owned_deck
      Current.user.decks.find(params[:deck_id])
    end

    def import_params
      @import_params ||= params.permit(:text, resolutions: {})
    end
end
