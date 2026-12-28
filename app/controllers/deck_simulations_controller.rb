class DeckSimulationsController < ApplicationController
  # Signed-in only; another user's private deck is simply not found (SIM-08, SIM-14).
  # Nothing is written (SIM-07).
  def show
    @deck = Deck.visible_to(Current.user).find(params[:deck_id])
    @form = Deck::SimulationForm.new(@deck, params)
    @legal = Deck::Legality.new(@form.saved_lines, ruleset: @deck.ruleset).legal?
    return unless @form.mode && !@form.blocked?
    return render :show, status: :unprocessable_entity unless @form.valid?
    return redirect_to deck_simulation_path(@deck, @form.canonical_params) unless @form.canonical?

    # Saved deck first, then the variant when there is one: same seed and samples (SIM-03).
    versions = { saved: @form.saved_lines }
    versions[:variant] = @form.variant_lines if @form.variant?
    results = versions.transform_values do |lines|
      simulator = Deck::Simulator.new(lines, seed: @form.seed, samples: @form.samples)
      next simulator.crypt_capacity_distribution if @form.mode == "crypt"

      simulator.draw_probability(section: @form.section, card_ids: @form.card_ids, at_least: @form.at_least, draws: @form.draws)
    end
    @form.mode == "crypt" ? @distributions = results : @estimates = results
  end
end
