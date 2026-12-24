class DeckSuggestionsController < ApplicationController
  COMPACT_PER_PAGE = 6

  # Owner only: another user's deck, public or not, is simply not found (SUG-11).
  def show
    @deck = Current.user.decks.find(params[:deck_id])
    return compact if params[:panel] == "compact"

    @suggestions = Deck::Suggestions.new(@deck, Current.user, params)
    @page = @suggestions.results(page: params[:page])
  end

  # Saves the style preference and shows the panel again with the same filters
  # and page (USA-04, USA-51). The owner is checked before anything is written.
  def update
    deck = Current.user.decks.find(params[:deck_id])
    Current.user.update!(prioritize_style: params[:prioritize_style] == "1")

    filters = Deck::Suggestions.new(deck, Current.user, params).filters
    page = Integer(params[:page].to_s, 10, exception: false)
    filters["page"] = page if page&.positive?
    redirect_to deck_suggestions_path(deck, filters), status: :see_other
  end

  private
    # The short list of the deck page (LAY-68, LAY-69): the first candidates of the tab, the ones
    # already in the deck among them (D7 = A); the tab is the only criterion it takes from the address.
    def compact
      @suggestions = Deck::Suggestions.new(@deck, Current.user, { "section" => params[:section], "exclude_present" => "0" })
      @page = @suggestions.results(per_page: COMPACT_PER_PAGE)
      ActiveRecord::Associations::Preloader.new(records: @page.records.map(&:card),
        associations: [ :clans, { card_disciplines: :discipline, card_discipline_requirements: :discipline } ]).call
      @copies = @deck.deck_cards.where(card_id: @page.records.map { _1.card.id }).pluck(:card_id, :quantity).to_h
      render :compact
    end
end
