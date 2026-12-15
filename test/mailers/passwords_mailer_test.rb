require "test_helper"

class PasswordsMailerTest < ActionMailer::TestCase
  def html(mail) = Nokogiri::HTML(mail.html_part.body.decoded)

  def inline(css_class) = EmailHelper.styles.fetch(css_class)

  test "reset addresses the user with a pt-BR subject and the reset link (BSD-36)" do
    user = users(:one)
    mail = PasswordsMailer.reset(user)

    assert_equal [ user.email_address ], mail.to
    assert_equal "Redefina sua senha", mail.subject
    token = mail.text_part.body.decoded[%r{/passwords/(\S+)/edit}, 1]
    assert_equal user, User.find_by_password_reset_token!(token)
    html_token = html(mail).at("a")["href"][%r{http://example.com/passwords/([^"/]+)/edit}, 1]
    assert_equal user, User.find_by_password_reset_token!(html_token)
  end

  test "reset keeps the plain text part as it was (BSD-34)" do
    user = users(:one)
    mail = PasswordsMailer.reset(user)
    token = mail.text_part.body.decoded[%r{/passwords/(\S+)/edit}, 1]

    assert_equal "Você pode redefinir sua senha em\nhttp://example.com/passwords/#{token}/edit\n\nEste link expira em 15 minutos.\n\n",
                 mail.text_part.body.decoded
  end

  test "reset html points to the same route and host as the text part, each part with its own token (BSD-30)" do
    mail = PasswordsMailer.reset(users(:one))
    link = html(mail).at("a")

    assert_match %r{\Ahttp://example.com/passwords/\S+/edit\z}, link["href"]
    assert_equal "esta página de redefinição", link.text
    assert_match %r{\Ahttp://example.com/passwords/\S+/edit\z}, mail.text_part.body.decoded.lines[1].strip
  end

  test "reset html has no header or footer text, only the phrases of the text part and the link label (BSD-34)" do
    visible = html(PasswordsMailer.reset(users(:one))).at("body").text.squish

    assert_equal "Você pode redefinir sua senha em esta página de redefinição. Este link expira em 15 minutos.", visible
  end

  test "reset styles each element with the declarations of its class (BSD-31)" do
    doc = html(PasswordsMailer.reset(users(:one)))

    assert_equal inline("text").split(";"), doc.at("p")["style"].split(";")
    assert_equal inline("link").split(";"), doc.at("a")["style"].split(";")
    assert_equal inline("wrapper").split(";"), doc.at("body > table")["style"].split(";")
    assert_equal inline("content").split(";"), doc.at("td[style*='border-top']")["style"].split(";")
  end

  test "reset html has no var(, theme attribute, script or stylesheet link (BSD-32)" do
    body = PasswordsMailer.reset(users(:one)).html_part.body.decoded

    assert_no_match(/var\(/, body)
    assert_no_match(/data-bs-theme/, body)
    assert_no_match(/<script/, body)
    assert_no_match(/<link[^>]+rel=["']stylesheet/, body)
    assert_no_match(/<style/, body)
  end

  test "reset lays out on presentation tables 600 wide with a 600px max (BSD-33)" do
    container = html(PasswordsMailer.reset(users(:one))).at("body > table table")

    assert_equal "presentation", container["role"]
    assert_equal "600", container["width"]
    assert_match(/max-width:600px/, container["style"])
  end

  test "reset is a white surface with crimson accents and no theme dependency (BSD-47)" do
    doc = html(PasswordsMailer.reset(users(:one)))

    assert_match(/background-color:#fff/, doc.at("body")["style"])
    assert_match(/color:#d60f35/, doc.at("a")["style"])
    assert_no_match(/data-bs-theme/, PasswordsMailer.reset(users(:one)).html_part.body.decoded)
  end
end
