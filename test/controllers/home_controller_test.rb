require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "root is public" do
    get root_path

    assert_response :success
  end
end
