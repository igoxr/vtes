class StyleProfilesController < ApplicationController
  # The profile of the signed-in user only: no id in the URL, so there is no
  # way to ask for another user's profile (STY-06).
  def show
    @profile = User::StyleProfile.new(Current.user)
  end
end
