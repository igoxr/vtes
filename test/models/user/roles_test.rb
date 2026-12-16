require "test_helper"

class User::RolesTest < ActiveSupport::TestCase
  setup { @user = users(:one) }

  test "TAI-01 only a user granted admin answers role?(admin)" do
    assert_not @user.role?(:admin)

    @user.grant_role!("admin")

    assert @user.role?(:admin)
    assert @user.role?("admin")
    assert_not @user.role?(:moderator)
    assert_not users(:two).role?(:admin)
  end

  test "TAI-15 grant_role! is idempotent and revoke_role! removes the association" do
    assert_equal :granted, @user.grant_role!("moderator")
    assert_equal :already_granted, @user.grant_role!("moderator")
    assert_equal 1, @user.user_roles.count
    assert_equal 1, Role.where(name: "moderator").count

    assert_equal :revoked, @user.revoke_role!("moderator")
    assert_equal :not_granted, @user.revoke_role!("moderator")
    assert_not @user.role?(:moderator)
  end

  test "TAI-15 any role other than admin or moderator is refused and nothing is stored" do
    assert_raises(ArgumentError) { @user.grant_role!("owner") }
    assert_raises(ArgumentError) { @user.revoke_role!("owner") }
    assert_equal 0, Role.count
    assert_raises(ActiveRecord::StatementInvalid) { Role.connection.execute("INSERT INTO roles (name, created_at, updated_at) VALUES ('owner', NOW(), NOW())") }
  end
end
