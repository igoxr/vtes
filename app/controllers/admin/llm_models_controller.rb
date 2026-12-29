module Admin
  # AST-42, AST-43, AST-47.
  class LlmModelsController < ApplicationController
    include LlmAdmin

    before_action :set_model, only: %i[edit update]

    def new
      provider = LlmProvider.where(default: false).find(params[:llm_provider_id])
      @model = provider.llm_models.build
    end

    def create
      provider = LlmProvider.where(default: false).find(params.expect(llm_model: [ :llm_provider_id ])[:llm_provider_id])
      @model = provider.llm_models.build(model_params)
      return redirect_to admin_llm_providers_path, notice: t(".saved") if @model.save

      render :new, status: :unprocessable_content
    end

    def edit
    end

    def update
      return redirect_to admin_llm_providers_path, notice: t(".saved") if @model.update(model_params)

      render :edit, status: :unprocessable_content
    end

    private
      def set_model
        @model = LlmModel.find(params[:id])
      end

      def model_params
        params.expect(llm_model: %i[name slug context_window input_price_per_mtok output_price_per_mtok active])
      end
  end
end
