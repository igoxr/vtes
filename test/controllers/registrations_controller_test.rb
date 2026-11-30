require "test_helper"

class RegistrationsControllerTest < ActionDispatch::IntegrationTest
  def valid_params(**overrides)
    { user: { email_address: "novo@example.com", username: "novo_usuario",
              password: "senha-segura", password_confirmation: "senha-segura" }.merge(overrides) }
  end

  test "new renders the sign-up form" do
    get new_registration_path
    assert_response :success
    assert_select "form input[name='user[email_address]']"
  end

  test "create with valid data makes an unconfirmed user, enqueues one email and starts no session" do
    assert_difference [ "User.count" ], 1 do
      assert_no_difference "Session.count" do
        assert_enqueued_emails 1 do
          post registration_path, params: valid_params
        end
      end
    end

    user = User.find_by!(email_address: "novo@example.com")
    assert_nil user.confirmed_at
    assert_equal true, user.prioritize_style
    assert_enqueued_email_with UserMailer, :confirmation, args: [ user ]
    assert_redirected_to new_session_path
    assert_nil cookies[:session_id]
  end

  test "create with invalid data returns 422 with pt-BR errors, no user and no email" do
    assert_no_difference "User.count" do
      assert_enqueued_emails 0 do
        post registration_path, params: valid_params(password: "curta", password_confirmation: "outra-senha")
      end
    end

    assert_response :unprocessable_content
    assert_select "li", /Senha é muito curto \(mínimo: 8 caracteres\)/
    assert_select "li", /Confirmação de senha não é igual a Senha/
  end

  test "create rejects blank fields with pt-BR errors" do
    assert_no_difference "User.count" do
      post registration_path, params: valid_params(email_address: "", username: "")
    end

    assert_response :unprocessable_content
    assert_select "li", /E-mail não pode ficar em branco/
    assert_select "li", /Username não pode ficar em branco/
  end

  test "create rejects a duplicate email in any case or with surrounding whitespace" do
    assert_no_difference "User.count" do
      post registration_path, params: valid_params(email_address: "  ONE@Example.com ")
    end

    assert_response :unprocessable_content
    assert_select "li", "E-mail já está em uso"
  end

  test "create rejects a duplicate username in any case" do
    assert_no_difference "User.count" do
      post registration_path, params: valid_params(username: "USER_ONE")
    end

    assert_response :unprocessable_content
    assert_select "li", "Username já está em uso"
  end

  test "the 11th attempt from the same IP within 3 minutes is rate limited" do
    10.times { post registration_path, params: valid_params(username: "x") }
    assert_response :unprocessable_content

    post registration_path, params: valid_params
    assert_redirected_to new_registration_path
    follow_redirect!
    assert_select "div", "Muitas tentativas. Tente novamente mais tarde."
  end

  test "signed-in user is redirected away from sign-up" do
    sign_in_as users(:one)

    get new_registration_path
    assert_redirected_to root_path
  end
end
