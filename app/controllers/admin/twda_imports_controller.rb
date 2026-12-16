module Admin
  class TwdaImportsController < ApplicationController
    # Prepended so it runs before the CSRF check: a person without the role gets
    # 404, never 422, and nothing is read or written first.
    prepend_before_action :authorize_import_access

    def index
      load_page
    end

    def create
      submission = ImportRun.submit(user: Current.user, upload: params[:file])
      return redirect_to admin_twda_imports_path, notice: t(".queued") if submission.success?

      @errors = submission.errors
      load_page
      render :index, status: :unprocessable_content
    end

    private
      def authorize_import_access
        return request_authentication unless resume_session

        allowed = action_name == "create" ? %i[admin] : %i[admin moderator]
        raise ActionController::RoutingError, "Not Found" unless allowed.any? { |role| Current.user.role?(role) }
      end

      def load_page
        @runs = ImportRun.recent.to_a
        @can_submit = Current.user.role?(:admin)
      end
  end
end
