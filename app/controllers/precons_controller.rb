# Public, read-only bundles/precons (LRF-08, LRF-09). Nothing here writes:
# products are loaded only by catalog:import (AD-046).
class PreconsController < ApplicationController
  allow_unauthenticated_access
  # Resumes the session so a signed-in user gets the authenticated layout.
  before_action :authenticated?

  rescue_from ActiveRecord::RecordNotFound, with: :precon_not_found

  def index
    @precons = Precon.joins(:card_set).includes(:card_set)
                     .order("card_sets.release_date", "card_sets.full_name", "card_sets.abbrev", :code)
    @copies = PreconCard.joins(:card).group(:precon_id, "cards.kind").sum(:quantity)
  end

  def show
    @precon = Precon.includes(:card_set, precon_cards: :card).find_by!(slug: params[:id])
    @sections = @precon.precon_cards.sort_by { [ _1.card.name, _1.card_id ] }.group_by { _1.card.kind }
  end

  private
    def precon_not_found
      render :not_found, status: :not_found
    end
end
