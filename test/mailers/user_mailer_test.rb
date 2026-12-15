require "test_helper"

class UserMailerTest < ActionMailer::TestCase
  def html(mail) = Nokogiri::HTML(mail.html_part.body.decoded)

  def inline(css_class) = EmailHelper.styles.fetch(css_class)

  test "confirmation addresses the user with a pt-BR subject and a valid confirmation link (BSD-36)" do
    user = users(:one)
    mail = UserMailer.confirmation(user)

    assert_equal [ user.email_address ], mail.to
    assert_equal "Confirme seu e-mail", mail.subject
    token = mail.text_part.body.decoded[%r{/confirmations/(\S+)}, 1]
    assert_equal user, User.find_by_token_for(:email_confirmation, token)
    html_token = html(mail).at("a")["href"][%r{http://example.com/confirmations/(.+)\z}, 1]
    assert_equal user, User.find_by_token_for(:email_confirmation, html_token)
  end

  test "confirmation keeps the plain text part as it was (BSD-34)" do
    mail = UserMailer.confirmation(users(:one))
    token = mail.text_part.body.decoded[%r{/confirmations/(\S+)}, 1]

    assert_equal "Para confirmar seu e-mail, acesse\nhttp://example.com/confirmations/#{token}\n\nO link expira em 24 horas.\n\n",
                 mail.text_part.body.decoded
  end

  test "confirmation html links to the same route and host as the text part (BSD-30)" do
    mail = UserMailer.confirmation(users(:one))
    link = html(mail).at("a")

    assert_match %r{\Ahttp://example.com/confirmations/\S+\z}, link["href"]
    assert_equal "este link de confirmação", link.text
    assert_match %r{\Ahttp://example.com/confirmations/}, mail.text_part.body.decoded.lines[1]
  end

  test "confirmation html has no header or footer text, only the phrases of the text part and the link label (BSD-34)" do
    mail = UserMailer.confirmation(users(:one))
    visible = html(mail).at("body").text.squish

    assert_equal "Para confirmar seu e-mail, acesse este link de confirmação. O link expira em 24 horas.", visible
    assert_equal 1, html(mail).css("body td").reject { _1.at_css("table") }.size, "the only leaf cell is the one with the yield"
  end

  test "confirmation styles each element with the declarations of its class (BSD-31)" do
    doc = html(UserMailer.confirmation(users(:one)))

    assert_equal inline("text").split(";"), doc.at("p")["style"].split(";")
    assert_equal inline("link").split(";"), doc.at("a")["style"].split(";")
    assert_equal inline("body").split(";"), doc.at("body")["style"].split(";")
    assert_equal inline("container").split(";"), doc.at("table table")["style"].split(";")
  end

  test "confirmation html has no var(, theme attribute, script or stylesheet link (BSD-32)" do
    body = UserMailer.confirmation(users(:one)).html_part.body.decoded

    assert_no_match(/var\(/, body)
    assert_no_match(/data-bs-theme/, body)
    assert_no_match(/<script/, body)
    assert_no_match(/<link[^>]+rel=["']stylesheet/, body)
    assert_no_match(/<style/, body)
  end

  test "confirmation lays out on presentation tables 600 wide with a 600px max (BSD-33)" do
    doc = html(UserMailer.confirmation(users(:one)))
    outer = doc.at("body > table")
    container = outer.at("table")

    assert_equal "presentation", outer["role"]
    assert_equal "100%", outer["width"]
    assert_equal "presentation", container["role"]
    assert_equal "600", container["width"]
    assert_match(/max-width:600px/, container["style"])
  end

  test "confirmation is a white surface with crimson accents and no theme dependency (BSD-47)" do
    body = UserMailer.confirmation(users(:one)).html_part.body.decoded

    assert_match(/background-color:#fff/, inline("body"))
    assert_match(/background-color:#fff/, inline("content"))
    assert_match(/border-top:4px solid #d60f35/, inline("content"))
    assert_match(/color:#d60f35/, inline("link"))
    assert_no_match(/data-bs-theme/, body)
  end
end
