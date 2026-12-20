# Public, read-only bundles/precons (LRF-08, LRF-09). Nothing here writes:
# products are loaded only by catalog:import (AD-046).
class PreconsController < ApplicationController
  VIEWS = %w[grouped flat].freeze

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
    @precon = Precon.includes(:card_set, precon_cards: { card: Deck::ListSummary::CARD_INCLUDES }).find_by!(slug: params[:id])
    @summary = Deck::ListSummary.new(entries(@precon))
    @q = params[:q].to_s.strip
    @type = params[:type].to_s.presence
    @view = params[:view].presence_in(VIEWS) || VIEWS.first
    @lines = @summary.filter(q: @q, type: @type)
  end

  private
    def entries(precon)
      precon.precon_cards.sort_by { [ _1.card.name, _1.card_id ] }.map do |line|
        card = line.card
        Deck::ListEntry.new(kind: card.kind, quantity: line.quantity, card:, name: card.name, types: card.card_type.split("/"), comment: nil)
      end
    end

    def precon_not_found
      render :not_found, status: :not_found
    end
end
