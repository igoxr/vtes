# Serves the signed-in user's own avatar variant, never anybody else's: there is no id in the
# URL and the Active Storage routes are off, so no blob URL is public (TAI-26).
class AccountAvatarsController < ApplicationController
  def show
    variant = helpers.avatar_variant(Current.user, params[:size])
    return head :not_found unless variant

    response.headers["Cache-Control"] = "private, max-age=300"
    response.headers["X-Content-Type-Options"] = "nosniff"
    send_data variant.download, type: variant.image.blob.content_type, disposition: :inline
  end
end
