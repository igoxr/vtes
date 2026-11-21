class ConfirmationsController < ApplicationController
  allow_unauthenticated_access
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_confirmation_path, alert: t("authentication.rate_limited") }

  def new
  end

  def create
    user = User.find_by(email_address: params[:email_address])
    UserMailer.confirmation(user).deliver_later if user && user.confirmed_at.nil?

    redirect_to new_session_path, notice: t(".resent")
  end

  def show
    if user = User.find_by_token_for(:email_confirmation, params[:token])
      user.update!(confirmed_at: Time.current)
      start_new_session_for user
      redirect_to root_path, notice: t(".confirmed")
    else
      redirect_to new_confirmation_path, alert: t(".invalid_link")
    end
  end
end
