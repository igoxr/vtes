class CardsController < ApplicationController
  allow_unauthenticated_access

  def index
    @search = Catalog::CardSearch.new(search_params)
    @page = @search.results(page: request.query_parameters["page"])
    ActiveRecord::Associations::Preloader.new(records: @page.records, associations: :clans).call
    @options = Catalog::FilterOptions.for(@search.kind)
  end

  def show
    @card = Card.includes(:clans, :card_attributes, card_disciplines: :discipline, card_discipline_requirements: :discipline,
                             card_artists: :artist, printings: [ :card_set, :printing_segments ])
                .find(params[:id].to_i)
  end

  private
    # A NUL byte cannot reach PostgreSQL (the driver raises ArgumentError), so
    # it is dropped from every submitted string, arrays included.
    def search_params
      request.query_parameters.deep_transform_values { |value| value.is_a?(String) ? value.delete("\0") : value }
    end
end
