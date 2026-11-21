require "test_helper"

class PasswordsControllerTest < ActionDispatch::IntegrationTest
  setup { @user = users(:one) }

  def assert_notice(text)
    assert_select "div", text
  end

  test "new renders the reset request form" do
    get new_password_path
    assert_response :success
    assert_select "form[action=?]", passwords_path
  end

  test "create for a known email sends one email and shows the neutral message" do
    assert_enqueued_emails 1 do
      post passwords_path, params: { email_address: @user.email_address }
    end
    assert_enqueued_email_with PasswordsMailer, :reset, args: [ @user ]
    assert_redirected_to new_session_path

    follow_redirect!
    assert_notice "Se houver uma conta com esse e-mail, enviamos as instruções para redefinir a senha."
  end

  test "create for an unknown email sends nothing and shows the same message" do
    assert_enqueued_emails 0 do
      post passwords_path, params: { email_address: "ninguem@example.com" }
    end
    assert_redirected_to new_session_path

    follow_redirect!
    assert_notice "Se houver uma conta com esse e-mail, enviamos as instruções para redefinir a senha."
  end

  test "the 11th reset request in 3 minutes is rate limited" do
    10.times { post passwords_path, params: { email_address: "ninguem@example.com" } }
    post passwords_path, params: { email_address: "ninguem@example.com" }

    assert_redirected_to new_password_path
    follow_redirect!
    assert_notice "Muitas tentativas. Tente novamente mais tarde."
  end

  test "edit with a valid token renders the form" do
    get edit_password_path(@user.password_reset_token)
    assert_response :success
    assert_select "form input[name=password]"
  end

  test "edit with a tampered token redirects with the invalid link message" do
    get edit_password_path("token adulterado")
    assert_redirected_to new_password_path

    follow_redirect!
    assert_notice "Link inválido ou expirado"
  end

  test "update with a valid token changes the password, destroys all sessions and redirects to sign-in" do
    sign_in_as(@user)
    @user.sessions.create!
    assert_operator @user.sessions.count, :>=, 2

    assert_changes -> { @user.reload.password_digest } do
      put password_path(@user.password_reset_token), params: { password: "nova-senha-1", password_confirmation: "nova-senha-1" }
    end

    assert_redirected_to new_session_path
    assert_equal 0, @user.sessions.count
    assert @user.authenticate("nova-senha-1")
    follow_redirect!
    assert_notice "Senha redefinida. Entre com a nova senha."
  end

  test "update with an expired token (16 minutes) leaves the password unchanged" do
    token = @user.password_reset_token

    travel 16.minutes do
      assert_no_changes -> { @user.reload.password_digest } do
        put password_path(token), params: { password: "nova-senha-1", password_confirmation: "nova-senha-1" }
      end
    end

    assert_redirected_to new_password_path
    follow_redirect!
    assert_notice "Link inválido ou expirado"
  end

  test "update with a tampered token leaves the password unchanged" do
    assert_no_changes -> { @user.reload.password_digest } do
      put password_path("#{@user.password_reset_token}x"), params: { password: "nova-senha-1", password_confirmation: "nova-senha-1" }
    end

    assert_redirected_to new_password_path
    follow_redirect!
    assert_notice "Link inválido ou expirado"
  end

  test "update with non matching passwords of valid length leaves the password and sessions unchanged" do
    sign_in_as(@user)
    token = @user.password_reset_token

    assert_no_changes -> { @user.reload.password_digest } do
      put password_path(token), params: { password: "senha-valida-1", password_confirmation: "senha-valida-2" }
    end

    assert_redirected_to edit_password_path(token)
    assert_equal 1, @user.sessions.count
    follow_redirect!
    assert_notice "Confirmação de senha não é igual a Senha"
  end
end
