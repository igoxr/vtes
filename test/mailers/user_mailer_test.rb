require "test_helper"

class UserMailerTest < ActionMailer::TestCase
  test "confirmation addresses the user with a pt-BR subject and a valid confirmation link" do
    user = users(:one)
    mail = UserMailer.confirmation(user)

    assert_equal [ user.email_address ], mail.to
    assert_equal "Confirme seu e-mail", mail.subject
    token = mail.text_part.body.decoded[%r{/confirmations/(\S+)}, 1]
    assert_equal user, User.find_by_token_for(:email_confirmation, token)
    assert_match %r{http://example.com/confirmations/#{Regexp.escape(token)}}, mail.html_part.body.decoded
  end
end
