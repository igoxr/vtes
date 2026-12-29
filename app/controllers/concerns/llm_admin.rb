# The provider and model pages: admins only, and others are told so (AST-47).
# Prepended so nothing is read or written first.
module LlmAdmin
  extend ActiveSupport::Concern

  included do
    prepend_before_action :authorize_llm_admin
  end

  private
    def authorize_llm_admin
      return request_authentication unless resume_session

      redirect_to root_path, alert: "Acesso restrito." unless Current.user.role?(:admin)
    end
end
