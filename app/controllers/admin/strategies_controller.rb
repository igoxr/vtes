module Admin
  # Admins create, edit and deactivate strategies and their signals; a strategy
  # is never deleted (STRAT-23). A change applies to the next classify, save or
  # import only: nothing here reclassifies stored decks (STRAT-24).
  class StrategiesController < ApplicationController
    include StrategyAdmin

    BLANK_SIGNALS = 3

    before_action :set_strategy, only: %i[edit update]

    def index
      @strategies = Strategy.includes(:signals).order(:name)
      @signatures = Strategy::ComboSignature.includes(:strategy, :signature_cards, :crypt_requirements).order(:position, :id)
      @setting = Strategy::Setting.current
      @audits = Strategy::ConfigAudit.recent.includes(:field_changes).limit(20)
    end

    def new
      @strategy = Strategy.new(kind: "score")
      build_blank_signals
    end

    def create
      @strategy = Strategy.new(strategy_params.merge(params.require(:strategy).permit(:key, :kind)))
      return redirect_to admin_strategies_path, notice: t(".saved") if save_audited(@strategy)

      build_blank_signals
      render :new, status: :unprocessable_content
    end

    def edit
      build_blank_signals
    end

    def update
      @strategy.assign_attributes(strategy_params)
      return redirect_to admin_strategies_path, notice: t(".saved") if save_audited(@strategy)

      build_blank_signals
      render :edit, status: :unprocessable_content
    end

    private
      def set_strategy
        @strategy = Strategy.find(params[:id])
      end

      # key and kind are set on creation only.
      def strategy_params
        params.require(:strategy).permit(:name, :active, :min_points, :ratio_threshold, :tie_break_position,
                                         signals_attributes: %i[id source pattern weight _destroy])
      end

      def build_blank_signals
        BLANK_SIGNALS.times { @strategy.signals.build(source: nil, weight: 1) }
      end
  end
end
