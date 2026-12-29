module Admin
  # AST-42..44, AST-47. No key is ever read here.
  class LlmProvidersController < ApplicationController
    include LlmAdmin

    before_action :set_provider, only: %i[edit update destroy]

    def index
      LlmProvider.fetch_default
      @providers = LlmProvider.includes(:llm_models).order(default: :desc, name: :asc)
      @refusals = Assistant::Question.recent_refusals_and_failures
    end

    def new
      @provider = LlmProvider.new(adapter_key: "openai_compatible")
    end

    def create
      @provider = LlmProvider.new(provider_params)
      return redirect_to admin_llm_providers_path, notice: t(".saved") if @provider.save

      render :new, status: :unprocessable_content
    end

    def edit
    end

    def update
      return redirect_to admin_llm_providers_path, notice: t(".saved") if @provider.update(provider_params)

      render :edit, status: :unprocessable_content
    end

    def destroy
      return redirect_to admin_llm_providers_path, notice: t(".removed") if @provider.destroy

      redirect_to admin_llm_providers_path, alert: @provider.errors.full_messages.to_sentence
    end

    private
      def set_provider
        @provider = LlmProvider.find(params[:id])
      end

      def provider_params = params.expect(llm_provider: %i[name adapter_key api_base_url active])
  end
end
