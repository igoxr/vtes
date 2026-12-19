require "test_helper"

class ApplicationHelperTest < ActionView::TestCase
  include ApplicationHelper

  test "action_label puts the aria-hidden icon before the text, with no whitespace, for button_to and form buttons (TAI-29)" do
    html = button_tag(type: "submit") { action_label(:"check2-circle", "Confirmar") }

    button = Nokogiri::HTML5.fragment(html).at_css("button[type=submit]")
    assert_equal %w[svg span], button.element_children.map(&:name)
    assert_equal "icon icon-check2-circle", button.at_css("svg[aria-hidden=true][focusable=false]")["class"]
    assert_equal "Confirmar", button.text
    assert_raises(ArgumentError) { action_label(:nope, "x") }
  end
end
