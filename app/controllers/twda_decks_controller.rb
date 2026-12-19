# Public, read-only TWDA listing and detail (TWDA-11..18, 21). Nothing here
# writes: the archive is loaded only by the twda:import task.
class TwdaDecksController < ApplicationController
  allow_unauthenticated_access
  # Resumes the session so a signed-in user gets the authenticated layout and the copy button.
  before_action :authenticated?

  rescue_from ActiveRecord::RecordNotFound, with: :deck_not_found

  DETAIL_INCLUDES = [ :archetype_disciplines, :auto_strategy, { strategy_correction: :strategy, event: :country, deck_cards: :card } ].freeze

  def index
    @search = Twda::DeckSearch.new(search_params)
    @page = @search.results(page: search_params["page"])
    @options = @search.options
  end

  def show
    @deck = Twda::Deck.includes(DETAIL_INCLUDES).find_by!(external_id: params[:id])
    @sections = @deck.deck_cards.group_by(&:kind)
    @strategy_admin = Current.user&.role?(:admin)
  end

  private
    def deck_not_found
      render :not_found, status: :not_found
    end

    # A NUL byte cannot reach PostgreSQL (the driver raises ArgumentError), so
    # it is dropped from every submitted string, arrays included.
    def search_params
      request.query_parameters.deep_transform_values { |value| value.is_a?(String) ? value.delete("\0") : value }
    end
end
