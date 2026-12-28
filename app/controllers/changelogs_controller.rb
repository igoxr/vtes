# Public version history, read from CHANGELOG.md (CHG-01).
class ChangelogsController < ApplicationController
  allow_unauthenticated_access
  # Resumes the session so a signed-in user gets the authenticated layout.
  before_action :authenticated?

  def show
    @versions = Changelog.read(Rails.configuration.x.changelog_path).reject(&:unpublished?)
  rescue Changelog::InvalidFormat, SystemCallError => error
    Rails.logger.error("changelog.invalid: #{error.class.name}: #{error.message}")
    @versions = nil
  end
end
