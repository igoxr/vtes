module Admin
  class KnowledgeController < ApplicationController
    # Prepended so it runs before the CSRF check: a person without the role gets
    # 404, never 422, and nothing is read or written first.
    prepend_before_action :authorize_knowledge_access

    def index
      @status = Knowledge::Status.new
      @can_sync = Current.user.role?(:admin)
    end

    # Always a job: inline, the request would last as long as the indexing.
    def create
      return redirect_to admin_knowledge_index_path, notice: t(".running") if Knowledge::Routine.running?

      Knowledge::SyncJob.perform_later
      redirect_to admin_knowledge_index_path, notice: t(".queued")
    end

    private
      def authorize_knowledge_access
        return request_authentication unless resume_session

        allowed = action_name == "create" ? %i[admin] : %i[admin moderator]
        raise ActionController::RoutingError, "Not Found" unless allowed.any? { |role| Current.user.role?(role) }
      end
  end
end
