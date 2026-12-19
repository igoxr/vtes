# The strategy configuration pages (STRAT-23, STRAT-26): only admins. Prepended
# so it runs before the CSRF check: a visitor goes to sign-in, a person without
# the admin role gets 404, and nothing is read or written first.
module StrategyAdmin
  extend ActiveSupport::Concern

  included do
    prepend_before_action :authorize_strategy_admin
  end

  private
    def authorize_strategy_admin
      return request_authentication unless resume_session

      raise ActionController::RoutingError, "Not Found" unless Current.user.role?(:admin)
    end

    # Saves with the admin validations and appends the audit in one transaction.
    def save_audited(record)
      Strategy::ConfigAudit.record!(record, actor: Current.user) { record.save(context: :admin) }
    end
end
