module Admin
  # Admins edit the global classification parameters: minimum coverage and
  # the Toolbox margin (STRAT-23, STRAT-26).
  class StrategySettingsController < ApplicationController
    include StrategyAdmin

    before_action :set_setting

    def edit
    end

    def update
      @setting.assign_attributes(params.require(:strategy_setting).permit(:min_coverage, :toolbox_margin))
      return redirect_to admin_strategies_path, notice: t(".saved") if save_audited(@setting)

      render :edit, status: :unprocessable_content
    end

    private
      def set_setting
        @setting = Strategy::Setting.find(1)
      end
  end
end
