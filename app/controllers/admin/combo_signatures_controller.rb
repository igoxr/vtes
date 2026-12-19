module Admin
  # Admins create, edit and deactivate Combo signatures: their cards by
  # alternative group and their crypt requirements (STRAT-23, STRAT-26).
  class ComboSignaturesController < ApplicationController
    include StrategyAdmin

    BLANK_ROWS = 3

    before_action :set_signature, only: %i[edit update]

    def new
      @signature = Strategy::ComboSignature.new(strategy: Strategy.find_by(kind: "combo"),
                                                position: Strategy::ComboSignature.maximum(:position).to_i + 1)
      build_blank_rows
    end

    def create
      @signature = Strategy::ComboSignature.new(signature_params)
      return redirect_to admin_strategies_path, notice: t(".saved") if save_audited(@signature)

      build_blank_rows
      render :new, status: :unprocessable_content
    end

    def edit
      build_blank_rows
    end

    def update
      @signature.assign_attributes(signature_params)
      return redirect_to admin_strategies_path, notice: t(".saved") if save_audited(@signature)

      build_blank_rows
      render :edit, status: :unprocessable_content
    end

    private
      def set_signature
        @signature = Strategy::ComboSignature.find(params[:id])
      end

      def signature_params
        params.require(:strategy_combo_signature).permit(:strategy_id, :name, :position, :active,
                                                         signature_cards_attributes: %i[id card_id min_quantity alternative_group _destroy],
                                                         crypt_requirements_attributes: %i[id kind value _destroy])
      end

      def build_blank_rows
        BLANK_ROWS.times do
          @signature.signature_cards.build(min_quantity: 1)
          @signature.crypt_requirements.build
        end
      end
  end
end
