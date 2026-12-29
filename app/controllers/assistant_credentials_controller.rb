# The user's own provider key: registered only after the provider accepts it
# (AST-34..36, AST-38, AST-41).
class AssistantCredentialsController < ApplicationController
  def show
    load_page
  end

  def create
    refusal = register
    return redirect_to assistant_credential_path, notice: t(".saved") unless refusal

    load_page
    flash.now[:alert] = refusal
    render :show, status: :unprocessable_content
  end

  def update
    credential = Current.user.llm_credential or raise ActiveRecord::RecordNotFound
    active = params[:active] == "1"
    credential.update_columns(active:, updated_at: Time.current)
    redirect_to assistant_credential_path, notice: t(active ? ".activated" : ".deactivated")
  end

  def destroy
    Current.user.llm_credential&.destroy!
    redirect_to assistant_credential_path, notice: t(".removed")
  end

  private
    def load_page
      @credential = Current.user.llm_credential
      @models = LlmModel.offered.to_a
      @encryption = UserLlmCredential.encryption_available?
    end

    # The message of why nothing was stored, or nil.
    def register
      return t("assistant.credential.no_encryption") unless UserLlmCredential.encryption_available?

      given = params.expect(credential: %i[llm_model_id api_key])
      model = LlmModel.offered.find_by(id: given[:llm_model_id])
      key = given[:api_key].to_s.strip
      return t("assistant.credential.no_model") unless model
      return t("assistant.credential.bad_key") if key.length < 8 || key.match?(/[[:space:][:cntrl:]]/)

      validate(model, key)
      store(model, key)
      nil
    rescue Ai::Chat::Error => error
      t("assistant.credential.refused", reason: t("assistant.failures.#{error.kind}"))
    end

    def validate(model, key)
      provider = model.llm_provider
      Ai::Chat.for(Assistant::Provider::Choice.new(
        name: provider.slug, model: model.slug, adapter_key: provider.adapter_key, base_url: provider.api_base_url,
        api_key: key, credential_id: nil, remote: true, timeout_seconds: nil, context_max_chars: nil,
        max_output_tokens: nil, context_window: model.context_window
      )).validate!
    end

    # A new record replaces the old one, which may no longer be readable.
    def store(model, key)
      UserLlmCredential.transaction do
        UserLlmCredential.where(user_id: Current.user.id).delete_all
        UserLlmCredential.create!(user: Current.user, llm_model: model, api_key: key, key_last4: key.last(4),
                                  validated_at: Time.current)
      end
    end
end
