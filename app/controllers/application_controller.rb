class ApplicationController < ActionController::Base
  include Authentication
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  # A deck write whose classification timed out is rolled back by its
  # transaction (SRC-26). The writing controller says where to go back to.
  rescue_from Strategy::SignalTimeout, with: :refuse_signal_timeout

  private
    def refuse_signal_timeout(error)
      Rails.logger.warn(error.message)
      redirect_to signal_timeout_path, alert: t("strategies.signal_timeout")
    end
end
