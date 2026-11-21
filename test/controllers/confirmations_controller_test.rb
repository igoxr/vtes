require "test_helper"

class ConfirmationsControllerTest < ActionDispatch::IntegrationTest
  setup { @user = users(:unconfirmed) }

  def token_for(user)
    user.generate_token_for(:email_confirmation)
  end

  def assert_invalid_link_with_resend_form
    assert_redirected_to new_confirmation_path
    follow_redirect!
    assert_select "div", "Link inválido ou expirado"
    assert_select "form[action=?]", confirmations_path
  end

  test "valid token confirms the user, starts a session and lands on home" do
    get confirmation_path(token_for(@user))

    assert_redirected_to root_path
    assert_not_nil @user.reload.confirmed_at
    assert cookies[:session_id]
    follow_redirect!
    assert_select "div", "E-mail confirmado"
  end

  test "expired token leaves the user unchanged and offers resend" do
    token = token_for(@user)
    travel 25.hours do
      get confirmation_path(token)
    end

    assert_nil @user.reload.confirmed_at
    assert_nil cookies[:session_id]
    assert_invalid_link_with_resend_form
  end

  test "tampered token leaves the user unchanged and offers resend" do
    get confirmation_path("#{token_for(@user)}x")

    assert_nil @user.reload.confirmed_at
    assert_nil cookies[:session_id]
    assert_invalid_link_with_resend_form
  end

  test "already used token leaves the user unchanged and offers resend" do
    token = token_for(@user)
    get confirmation_path(token)
    confirmed_at = @user.reload.confirmed_at
    delete session_path

    travel 1.minute do
      get confirmation_path(token)
    end

    assert_equal confirmed_at, @user.reload.confirmed_at
    assert_nil cookies[:session_id].presence
    assert_invalid_link_with_resend_form
  end

  test "resend page renders the form" do
    get new_confirmation_path
    assert_response :success
    assert_select "form[action=?]", confirmations_path
  end

  test "resend for an unconfirmed email sends one email and shows the neutral message" do
    assert_enqueued_emails 1 do
      post confirmations_path, params: { email_address: " UNCONFIRMED@example.com " }
    end
    assert_enqueued_email_with UserMailer, :confirmation, args: [ @user ]
    assert_redirected_to new_session_path
    follow_redirect!
    assert_select "div", /Se houver uma conta não confirmada/
  end

  test "resend for an unknown email sends nothing and shows the same neutral message" do
    assert_enqueued_emails 0 do
      post confirmations_path, params: { email_address: "ninguem@example.com" }
    end
    assert_redirected_to new_session_path
    follow_redirect!
    assert_select "div", /Se houver uma conta não confirmada/
  end

  test "resend for an already confirmed email sends nothing and shows the same neutral message" do
    assert_enqueued_emails 0 do
      post confirmations_path, params: { email_address: users(:one).email_address }
    end
    assert_redirected_to new_session_path
    follow_redirect!
    assert_select "div", /Se houver uma conta não confirmada/
  end

  test "the 11th resend in 3 minutes is rate limited" do
    10.times { post confirmations_path, params: { email_address: "ninguem@example.com" } }
    post confirmations_path, params: { email_address: "ninguem@example.com" }

    assert_redirected_to new_confirmation_path
    follow_redirect!
    assert_select "div", "Muitas tentativas. Tente novamente mais tarde."
  end
end
