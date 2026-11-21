require "test_helper"

class PasswordsMailerTest < ActionMailer::TestCase
  test "reset addresses the user with a pt-BR subject and the reset link" do
    user = users(:one)
    mail = PasswordsMailer.reset(user)

    assert_equal [ user.email_address ], mail.to
    assert_equal "Redefina sua senha", mail.subject
    token = mail.text_part.body.decoded[%r{/passwords/(\S+)/edit}, 1]
    assert_equal user, User.find_by_password_reset_token!(token)
    html_token = mail.html_part.body.decoded[%r{http://example.com/passwords/([^"/]+)/edit}, 1]
    assert_equal user, User.find_by_password_reset_token!(html_token)
  end
end
