require "test_helper"

class AccountsControllerTest < ActionDispatch::IntegrationTest
  test "show redirects to sign-in when not logged in" do
    get account_path

    assert_redirected_to new_session_path
  end

  test "show displays the signed-in user's email and username" do
    sign_in_as(users(:one))

    get account_path

    assert_response :success
    assert_select "dd", text: "one@example.com"
    assert_select "dd", text: "user_one"
    assert_select "dd", text: "two@example.com", count: 0
  end
end
