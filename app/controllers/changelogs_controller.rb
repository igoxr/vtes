# Public version history, read from CHANGELOG.md (CHG-01).
class ChangelogsController < ApplicationController
  allow_unauthenticated_access
  # Resumes the session so a signed-in user gets the authenticated layout.
  before_action :authenticated?

  def show
  end
end
