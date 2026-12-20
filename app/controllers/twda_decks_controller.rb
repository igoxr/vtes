# Public, read-only TWDA listing and detail (TWDA-11..18, 21). Nothing here
# writes: the archive is loaded only by the twda:import task.
class TwdaDecksController < ApplicationController
  include TwdaDeckDetail

  allow_unauthenticated_access
  # Resumes the session so a signed-in user gets the authenticated layout and the copy button.
  before_action :authenticated?

  rescue_from ActiveRecord::RecordNotFound, with: :deck_not_found

  def index
    @search = Twda::DeckSearch.new(search_params)
    @page = @search.results(page: search_params["page"])
    @options = @search.options
  end

  def show
    load_detail(external_id: params[:id])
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
