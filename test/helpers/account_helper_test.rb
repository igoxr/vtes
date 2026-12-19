require "test_helper"

class AccountHelperTest < ActionView::TestCase
  include AccountHelper
  include AvatarHelper

  test "user_initials takes the first letter of the first two username parts, or the first two letters of one part (TAI-17)" do
    assert_equal "UO", user_initials(users(:one))
    assert_equal "PR", user_initials(User.new(username: "probe"))
    assert_equal "DK", user_initials(User.new(username: "dark-knight.of_night"))
    assert_equal "AB", user_initials(User.new(username: "_ab__"))
  end

  test "user_role_label is Administrador, else Moderador, else Usuário (TAI-17)" do
    user = users(:one)
    assert_equal "Usuário", user_role_label(user)

    user.grant_role!("moderator")
    assert_equal "Moderador", user_role_label(user)

    user.grant_role!("admin")
    assert_equal "Administrador", user_role_label(user)

    user.revoke_role!("moderator")
    assert_equal "Administrador", user_role_label(user)
  end

  test "member_since names the month and year of the sign-up in pt-BR (TAI-23)" do
    user = users(:one)
    user.update_column(:created_at, Time.zone.local(2026, 12, 3, 10))

    assert_equal "Membro desde dezembro de 2026", member_since(user)
  end

  test "member_since_short is Desde with the capitalised abbreviated month and the 2-digit year of the sign-up, for the sidebar card (TAI-30)" do
    user = users(:one)
    user.update_column(:created_at, Time.zone.local(2026, 12, 3, 10))

    assert_equal "Desde Dez/26", member_since_short(user)
    user.update_column(:created_at, Time.zone.local(2025, 3, 31, 10))
    assert_equal "Desde Mar/25", member_since_short(user)
    assert_equal "Membro desde março de 2025", member_since(user), "the dropdown keeps the full month"
  end

  test "avatar_variant is nil without an attachment, for a non-image blob and for an image the processor rejects (TAI-25)" do
    user = users(:two)
    assert_nil avatar_variant(user, :sidebar)

    force_avatar(user, io: file_fixture("not_an_image.png").open)
    assert_nil avatar_variant(user.reload, :sidebar)

    user.avatar.attachment.destroy!
    force_avatar(user, io: corrupt_png)
    assert_nil avatar_variant(user.reload, :menu)
  end

  test "avatar_variant returns the processed square variant of a valid image (TAI-25)" do
    user = users(:one)
    attach_avatar(user)

    assert_equal [ 40, 40 ], dimensions(avatar_variant(user, :sidebar).download)
  end

  test "two users with avatars get different avatar URLs, and a new attachment changes the URL (TAI-26)" do
    one = users(:one)
    two = users(:two)
    attach_avatar(one)
    attach_avatar(two, "avatar_blue.png")

    src = ->(user) { Nokogiri::HTML.fragment(avatar_tag(user, :sidebar)).at_css("img")["src"] }
    first = src.(one)
    assert_not_equal first, src.(two)

    attach_avatar(one, "avatar_blue.png")
    assert_not_equal first, src.(one.reload)
  end

  test "avatar_tag renders the private route as an image with empty alt, or the initials (TAI-25)" do
    user = users(:one)

    assert_dom_equal '<span class="avatar-initials rounded-circle" aria-hidden="true">UO</span>', avatar_tag(user, :sidebar)

    attach_avatar(user)
    html = Nokogiri::HTML.fragment(avatar_tag(user, :menu)).at_css("img")
    assert_equal account_avatar_path(:menu, v: user.avatar.blob.checksum), html["src"]
    assert_equal "", html["alt"]
    assert_equal %w[64 64], [ html["width"], html["height"] ]
    assert_includes html["class"], "avatar-photo"
    assert_not_includes html["src"], "active_storage"
  end
end
