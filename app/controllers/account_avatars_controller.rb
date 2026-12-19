# Serves the signed-in user's own avatar variant, never anybody else's: there is no id in the
# URL and the Active Storage routes are off, so no blob URL is public (TAI-26).
# The URL carries the attachment's version (`v`), so the browser never reuses a previous
# user's image cached under the same path; a missing or stale `v` answers 404 (V2-01).
class AccountAvatarsController < ApplicationController
  def show
    variant = helpers.avatar_variant(Current.user, params[:size])
    return head :not_found unless variant && params[:v].present? && params[:v] == helpers.avatar_version(Current.user)

    response.headers["Cache-Control"] = "no-store"
    response.headers["Vary"] = "Cookie"
    response.headers["X-Content-Type-Options"] = "nosniff"
    send_data variant.download, type: variant.image.blob.content_type, disposition: :inline
  end
end
