require "test_helper"

class UserTest < ActiveSupport::TestCase
  def build_user(**attrs)
    User.new({ email_address: "new@example.com", username: "new_user", password: "password" }.merge(attrs))
  end

  def raw_insert(email_address:, username:)
    User.connection.execute(<<~SQL)
      INSERT INTO users (email_address, username, password_digest, created_at, updated_at)
      VALUES (#{User.connection.quote(email_address)}, #{User.connection.quote(username)}, 'x', NOW(), NOW())
    SQL
  end

  test "a user created by the model prioritizes their style (USA-02)" do
    user = build_user
    user.save!
    assert_equal true, user.reload.prioritize_style
  end

  test "a row inserted without the column is read as prioritizing style (USA-02)" do
    raw_insert(email_address: "raw@example.com", username: "raw_user")
    assert_equal true, User.find_by!(username: "raw_user").prioritize_style
  end

  test "the style preference is a value per user (USA-01)" do
    users(:one).update!(prioritize_style: false)

    assert_equal false, users(:one).reload.prioritize_style
    assert_equal true, users(:two).reload.prioritize_style
  end

  test "downcases and strips email_address" do
    user = User.new(email_address: " DOWNCASED@EXAMPLE.COM ")
    assert_equal("downcased@example.com", user.email_address)
  end

  test "valid with email, username and password" do
    assert build_user.valid?
  end

  test "requires email_address" do
    user = build_user(email_address: "")
    assert_not user.valid?
    assert_includes user.errors.full_messages, "E-mail não pode ficar em branco"
  end

  test "rejects malformed email_address" do
    user = build_user(email_address: "not-an-email")
    assert_not user.valid?
    assert_includes user.errors.full_messages, "E-mail não é válido"
  end

  test "rejects email_address taken with different case and surrounding spaces" do
    user = build_user(email_address: "  ONE@Example.COM ")
    assert_not user.valid?
    assert_includes user.errors.full_messages, "E-mail já está em uso"
  end

  test "requires username" do
    user = build_user(username: "")
    assert_not user.valid?
    assert_includes user.errors.full_messages, "Username não pode ficar em branco"
  end

  test "username length must be between 5 and 30" do
    assert_not build_user(username: "a" * 4).valid?
    assert build_user(username: "a" * 5).valid?
    assert build_user(username: "a" * 30).valid?
    assert_not build_user(username: "a" * 31).valid?
  end

  test "username accepts only a-z, 0-9, underscore and hyphen" do
    assert build_user(username: "ab_c-9").valid?
    assert_not build_user(username: "user.name").valid?
    assert_not build_user(username: "user name").valid?
    assert_not build_user(username: "usérname").valid?
  end

  test "downcases username" do
    assert_equal "newuser", build_user(username: "NewUser").username
    assert build_user(username: "NewUser").valid?
  end

  test "rejects username taken with different case" do
    user = build_user(username: "USER_One")
    assert_not user.valid?
    assert_includes user.errors.full_messages, "Username já está em uso"
  end

  test "password must have at least 8 characters" do
    assert_not build_user(password: "a" * 7).valid?
    assert build_user(password: "a" * 8).valid?
  end

  test "rejects password longer than 72 bytes" do
    assert build_user(password: "a" * 72).valid?

    user = build_user(password: "á" * 37) # 37 characters, 74 bytes
    assert_not user.valid?
    assert_includes user.errors.full_messages, "Senha é muito longa (máximo: 72 bytes)"
  end

  test "database rejects duplicate email_address ignoring case" do
    assert_raises(ActiveRecord::RecordNotUnique) do
      raw_insert(email_address: "ONE@EXAMPLE.COM", username: "other_user")
    end
  end

  test "database rejects duplicate username" do
    assert_raises(ActiveRecord::RecordNotUnique) do
      raw_insert(email_address: "other@example.com", username: "user_one")
    end
  end

  test "confirmation token resolves within 24 hours" do
    user = users(:one)
    user.update!(confirmed_at: nil)
    token = user.generate_token_for(:email_confirmation)

    travel 24.hours - 1.second
    assert_equal user, User.find_by_token_for(:email_confirmation, token)
  end

  test "confirmation token expires after 24 hours" do
    user = users(:one)
    user.update!(confirmed_at: nil)
    token = user.generate_token_for(:email_confirmation)

    travel 24.hours + 1.second
    assert_nil User.find_by_token_for(:email_confirmation, token)
  end

  test "confirmation token is single use" do
    user = users(:one)
    user.update!(confirmed_at: nil)
    token = user.generate_token_for(:email_confirmation)

    user.update!(confirmed_at: Time.current)
    assert_nil User.find_by_token_for(:email_confirmation, token)
  end
end
