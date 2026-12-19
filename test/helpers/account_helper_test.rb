require "test_helper"

class AccountHelperTest < ActionView::TestCase
  include AccountHelper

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
end
