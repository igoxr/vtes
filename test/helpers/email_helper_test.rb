require "test_helper"

class EmailHelperTest < ActionView::TestCase
  include EmailHelper

  setup { EmailHelper.instance_variable_set(:@styles, nil) }
  teardown { EmailHelper.instance_variable_set(:@styles, nil) }

  test "email_style returns the declarations of the compiled class (BSD-31)" do
    css = Rails.root.join("app/assets/builds/mailer.css").read
    declarations = css[/\.email-link\{([^}]*)\}/, 1]

    assert_equal declarations, email_style(:link)
    assert_match(/text-decoration:underline/, email_style("link"))
  end

  test "email_style raises for a class the build does not have (BSD-31)" do
    error = assert_raises(EmailHelper::MissingStyle) { email_style(:nope) }
    assert_match(/\.email-nope/, error.message)
  end

  test "styles raises when the compiled css is missing instead of sending a bare e-mail (BSD-31)" do
    missing = Rails.root.join("tmp/does-not-exist-mailer.css")

    assert_raises(EmailHelper::MissingStyle) { EmailHelper.styles(missing) }
  end

  test "the compiled mailer.css has flat .email-* rules and no var( (BSD-32)" do
    css = Rails.root.join("app/assets/builds/mailer.css").read

    assert_no_match(/var\(/, css)
    assert_equal %w[body container content link text wrapper], EmailHelper.styles.keys.sort
    EmailHelper.styles.each_value { |declarations| assert_no_match(/var\(|--bs-/, declarations) }
  end
end
