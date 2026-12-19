require "test_helper"

# Sign in and out from the top bar and the sidebar (TAI-17, TAI-18, TAI-19).
class AccountNavTest < ActionDispatch::IntegrationTest
  setup { @one = users(:one) }

  def t(key) = I18n.t(key)

  # The top bar and the sidebar nav, each with its "Conta" group.
  PLACES = [ "body > nav", "body > aside nav" ].freeze

  def account_group(place)
    css_select("#{place} [role=group][aria-label='#{t("layouts.application.account_label")}']").sole
  end

  test "a signed-in user sees the name and Sair in the top bar and in the sidebar (TAI-17)" do
    sign_in_as @one
    get root_path

    PLACES.each do |place|
      group = account_group(place)
      assert_equal [ @one.username ], group.css("span").map(&:text), place
      assert_equal [ [ session_path, t("layouts.application.sign_out") ] ],
                   group.css("form.button_to").map { [ _1["action"], _1.at_css("button").text ] }, place
      assert_empty group.css("a"), place
    end
  end

  test "a signed-out visitor sees Entrar and Cadastrar in the top bar and in the sidebar (TAI-17)" do
    get root_path

    PLACES.each do |place|
      group = account_group(place)
      assert_equal [ [ t("layouts.application.sign_in"), new_session_path ], [ t("layouts.application.sign_up"), new_registration_path ] ],
                   group.css("a").map { [ _1.text, _1["href"] ] }, place
      assert_empty group.css("form, button"), place
    end
    assert_select "form.button_to[action=?]", session_path, 0
  end

  test "Sair in either place sends a CSRF-protected DELETE to the session and ends it (TAI-18)" do
    previous = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = true

    PLACES.each do |place|
      sign_in_as @one
      get root_path

      form = account_group(place).css("form.button_to[action='#{session_path}']").sole
      assert_equal "post", form["method"], place
      assert_equal "delete", form.at_css("input[name=_method]")["value"], place
      token = form.at_css("input[name=authenticity_token]")["value"]
      assert token.present?, place

      assert_no_difference -> { Session.count }, place do
        post session_path, params: { _method: "delete" }
      end
      assert_response :unprocessable_content

      assert_difference -> { Session.count }, -1, place do
        post session_path, params: { _method: "delete", authenticity_token: token }
      end
      assert_response :see_other
      assert_redirected_to new_session_path
    end
  ensure
    ActionController::Base.allow_forgery_protection = previous
  end

  test "the account controls are a labelled group of native links and buttons with visible text and the global focus style (TAI-19)" do
    [ false, true ].each do |signed_in|
      sign_in_as @one if signed_in
      get root_path

      PLACES.each do |place|
        controls = account_group(place).css("a, button, input:not([type=hidden]), select, textarea, [tabindex]")
        assert_not_empty controls, place
        controls.each do |control|
          assert_includes %w[a button], control.name, place
          assert control.text.strip.present?, place
          assert_nil control["aria-label"], place
          assert_nil control["tabindex"], place
          assert_nil control["aria-current"], place
          assert (control.classes & %w[nav-link btn]).any?, place
        end
      end
      assert_select "body > aside .nav.flex-column [role=group][aria-label]", 0
    end

    css = Rails.root.join("app/assets/builds/application.css").read.gsub(/\s+/, "")
    assert_match(/:is\(\.btn,[^)]*\.nav-link[^)]*\):focus-visible/, css)
  end
end
