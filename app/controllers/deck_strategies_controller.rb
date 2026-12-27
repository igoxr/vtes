# The owner of a deck identifies its strategy category, or corrects and
# restores it, from the deck page (STRAT-28, STRAT-32). Another user's deck is
# simply not found.
class DeckStrategiesController < ApplicationController
  include DeckPage

  before_action :set_deck

  def classify
    classification = @deck.with_lock { @deck.reclassify_strategy! }
    return redirect_to(deck_path(@deck), notice: t(".classified")) if classification.eligible?

    render_deck(problems: classification.problems)
  end

  def update
    Strategy::Correction.set!(@deck, params[:strategy].to_s, actor: Current.user)
    redirect_to deck_path(@deck), notice: t(".saved")
  rescue Strategy::Correction::InvalidStrategy
    render_deck(problems: [ t(".invalid") ])
  rescue Strategy::Correction::IneligibleDeck => error
    render_deck(problems: error.problems.presence || [ t("deck_strategies.pending") ])
  end

  def destroy
    Strategy::Correction.remove!(@deck, actor: Current.user)
    redirect_to deck_path(@deck), notice: t(".removed")
  rescue Strategy::Correction::IneligibleDeck => error
    render_deck(problems: error.problems.presence || [ t("deck_strategies.pending") ])
  end

  private
    def signal_timeout_path = deck_path(@deck)

    def set_deck
      @deck = Current.user.decks.find(params[:deck_id])
    end

    def render_deck(problems:)
      @strategy_problems = problems
      load_deck_page(Deck.find(@deck.id))
      render "decks/show", status: :unprocessable_content
    end
end
