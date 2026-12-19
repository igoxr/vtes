# An admin corrects or restores a TWDA deck's strategy category, or recomputes
# its automatic value, from the detail page (STRAT-10, STRAT-11, STRAT-13, STRAT-29).
class TwdaDeckStrategiesController < ApplicationController
  # Prepended so it runs before the CSRF check: a visitor goes to sign-in, a
  # person without the admin role gets 404, and nothing is read or written first.
  prepend_before_action :authorize_admin
  before_action :set_deck

  def update
    Strategy::Correction.set!(@deck, params[:strategy].to_s, actor: Current.user)
    redirect_to twda_deck_path(@deck), notice: t(".saved")
  rescue Strategy::Correction::InvalidStrategy
    @correction_error = t(".invalid")
    @deck = Twda::Deck.includes(TwdaDecksController::DETAIL_INCLUDES).find(@deck.id)
    @sections = @deck.deck_cards.group_by(&:kind)
    @strategy_admin = true
    render "twda_decks/show", status: :unprocessable_content
  end

  def classify
    if Twda::StrategyClassification.reclassify!(@deck) == :ok
      redirect_to twda_deck_path(@deck), notice: t(".classified")
    else
      redirect_to twda_deck_path(@deck), alert: t(".import_in_progress")
    end
  end

  def destroy
    Strategy::Correction.remove!(@deck, actor: Current.user)
    redirect_to twda_deck_path(@deck), notice: t(".removed")
  end

  private
    def authorize_admin
      return request_authentication unless resume_session

      raise ActionController::RoutingError, "Not Found" unless Current.user.role?(:admin)
    end

    def set_deck
      @deck = Twda::Deck.find_by!(external_id: params[:twda_deck_id])
    end
end
