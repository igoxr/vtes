require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  setup { @user = users(:one) }

  test "new renders the sign-in form with links" do
    get new_session_path
    assert_response :success
    assert_select "form[action=?]", session_path
    assert_select "a[href=?]", new_confirmation_path
  end

  test "create with valid credentials starts a session and lands on home" do
    assert_difference "Session.count", 1 do
      post session_path, params: { email_address: @user.email_address, password: "password" }
    end

    assert_redirected_to root_path
    assert cookies[:session_id]
  end

  test "create with a wrong password shows the generic message and starts no session" do
    assert_no_difference "Session.count" do
      post session_path, params: { email_address: @user.email_address, password: "wrong" }
    end

    assert_redirected_to new_session_path
    assert_nil cookies[:session_id]
    follow_redirect!
    assert_select "div", "E-mail ou senha inválidos"
  end

  test "create with an unknown email shows the same generic message" do
    post session_path, params: { email_address: "ninguem@example.com", password: "password" }

    assert_redirected_to new_session_path
    assert_nil cookies[:session_id]
    follow_redirect!
    assert_select "div", "E-mail ou senha inválidos"
  end

  test "create with an unconfirmed user starts no session and offers resend" do
    assert_no_difference "Session.count" do
      post session_path, params: { email_address: users(:unconfirmed).email_address, password: "password" }
    end

    assert_redirected_to new_session_path
    assert_nil cookies[:session_id]
    follow_redirect!
    assert_select "div", "Confirme seu e-mail para entrar"
    assert_select "a[href=?]", new_confirmation_path
  end

  test "the 11th attempt in 3 minutes is rate limited" do
    10.times { post session_path, params: { email_address: @user.email_address, password: "wrong" } }
    post session_path, params: { email_address: @user.email_address, password: "wrong" }

    assert_redirected_to new_session_path
    follow_redirect!
    assert_select "div", "Muitas tentativas. Tente novamente mais tarde."
  end

  test "destroy ends the current session and redirects to sign-in" do
    sign_in_as(@user)

    assert_difference "Session.count", -1 do
      delete session_path
    end

    assert_redirected_to new_session_path
    assert_empty cookies[:session_id]
  end

  test "signed-in user is redirected away from sign-in" do
    sign_in_as(@user)

    get new_session_path
    assert_redirected_to root_path
  end
end
