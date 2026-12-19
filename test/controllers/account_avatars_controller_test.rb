require "test_helper"

class AccountAvatarsControllerTest < ActionDispatch::IntegrationTest
  include AvatarHelper

  setup do
    @owner = users(:one)
    attach_avatar(@owner)
  end

  test "the owner gets the 40x40 sidebar variant as a private inline image (TAI-26)" do
    sign_in_as @owner

    get account_avatar_path(:sidebar, v: @owner.avatar.blob.checksum)

    assert_response :success
    assert_equal "image/png", response.media_type
    assert_equal [ 40, 40 ], dimensions(response.body)
    # V2-01: "private, max-age=300" let the browser show the previous user's image under the
    # same URL; now the URL is versioned and no cache keeps the response.
    assert_equal "no-store", response.headers["Cache-Control"]
    assert_includes response.headers["Vary"].split(", "), "Cookie"
    assert_equal "nosniff", response.headers["X-Content-Type-Options"]
    assert_match(/\Ainline/, response.headers["Content-Disposition"])
  end

  test "the owner gets the 64x64 menu variant (TAI-25)" do
    sign_in_as @owner

    get account_avatar_path(:menu, v: @owner.avatar.blob.checksum)

    assert_response :success
    assert_equal [ 64, 64 ], dimensions(response.body)
  end

  test "another user never receives the owner's avatar and has no route to it (TAI-26)" do
    sign_in_as users(:two)

    [ account_avatar_path(:sidebar), account_avatar_path(:sidebar, v: @owner.avatar.blob.checksum) ].each do |path|
      get path
      assert_response :not_found, path
    end
    assert_not_equal @owner.avatar.variant(:sidebar).processed.download, response.body
    assert_equal "/account/avatar/sidebar", account_avatar_path(:sidebar), "no user id in the URL"
  end

  test "a visitor is sent to the sign in (TAI-26)" do
    get account_avatar_path(:sidebar)

    assert_redirected_to new_session_path
  end

  test "an unknown size, a user without avatar and an unprocessable attachment answer 404 (TAI-25)" do
    sign_in_as users(:two)
    get account_avatar_path(:menu)
    assert_response :not_found

    get "/account/avatar/huge"
    assert_response :not_found

    force_avatar(users(:two), io: corrupt_png)
    get account_avatar_path(:menu, v: users(:two).reload.avatar.blob.checksum)
    assert_response :not_found
  end

  test "a missing or stale avatar version answers 404, so no image is served under another version's URL (TAI-26)" do
    sign_in_as @owner
    old = @owner.avatar.blob.checksum

    get account_avatar_path(:sidebar)
    assert_response :not_found

    attach_avatar(@owner, "avatar_blue.png")
    get account_avatar_path(:sidebar, v: old)
    assert_response :not_found

    get account_avatar_path(:sidebar, v: @owner.reload.avatar.blob.checksum)
    assert_response :success
  end

  test "the Active Storage routes are off: no blob, representation or direct upload URL exists (TAI-26)" do
    sign_in_as @owner
    blob = @owner.avatar.blob

    [ "/rails/active_storage/blobs/redirect/#{blob.signed_id}/avatar.png",
      "/rails/active_storage/blobs/proxy/#{blob.signed_id}/avatar.png",
      "/rails/active_storage/disk/abc/avatar.png",
      "/rails/active_storage/direct_uploads" ].each do |path|
      get path
      assert_response :not_found, path
    end
    assert_empty Rails.application.routes.routes.select { |route| route.path.spec.to_s.include?("active_storage") }
  end
end
