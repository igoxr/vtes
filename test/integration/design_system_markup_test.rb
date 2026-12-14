require "test_helper"

# Accessibility markup of the design system on the rendered pages
# (DSY-03, DSY-10, DSY-19 to DSY-22).
class DesignSystemMarkupTest < ActionDispatch::IntegrationTest
  setup { @one = users(:one) }

  def t(key) = I18n.t(key)

  # Main navigation in order, as [label, path]; the last two need a session.
  def main_links(authenticated:)
    links = [
      [ t("app.name"), root_path ],
      [ t("layouts.application.catalog"), cards_path ],
      [ t("layouts.application.twda"), twda_decks_path ]
    ]
    links += [ [ t("layouts.application.collection"), collection_path ], [ t("layouts.application.decks"), decks_path ] ] if authenticated
    links
  end

  def first_focusable
    css_select("body *").find { %w[a button input select textarea].include?(_1.name) }
  end

  test "the layout declares pt-BR on anonymous and authenticated pages (DSY-10)" do
    get root_path
    assert_select "html[lang=pt-BR]"

    sign_in_as @one
    get decks_path
    assert_select "html[lang=pt-BR]"
  end

  test "the main nav is a labeled direct child of body, with VTES first and the links in order (DSY-19, DSY-29)" do
    get root_path

    assert_select "body > nav", 1
    assert_select "body > nav[aria-label=?]", t("layouts.application.nav_label")
    assert_equal main_links(authenticated: false), css_select("body > nav a").map { [ _1.text, _1["href"] ] }

    sign_in_as @one
    get root_path

    assert_equal main_links(authenticated: true), css_select("body > nav a").map { [ _1.text, _1["href"] ] }
  end

  test "each main nav link marks only itself as the current page (DSY-20)" do
    sign_in_as @one

    main_links(authenticated: true).each do |label, path|
      get path

      assert_select "body > nav a[aria-current]", 1
      assert_select "body > nav a[aria-current=page][href=?]", path, text: label
    end
  end

  test "a subpage of a nav link marks no main nav link as current (DSY-20)" do
    deck = Deck.create!(user: @one, name: "Deck A")
    sign_in_as @one

    get deck_path(deck)

    assert_select "body > nav a[aria-current]", 0
  end

  test "the skip link is the first focusable element and main#conteudo wraps the page (DSY-21)" do
    get new_session_path

    link = first_focusable
    assert_equal "a", link.name
    assert_equal "#conteudo", link["href"]
    assert_equal t("layouts.application.skip_link"), link.text
    assert_select "main#conteudo", 1
    assert_select "main#conteudo h1", t("sessions.new.title")
  end

  test "the flash alert is a div.flash--alert with the exact message and no inline style (DSY-22)" do
    post session_path, params: { email_address: @one.email_address, password: "wrong" }
    follow_redirect!

    assert_select "main#conteudo > div.flash.flash--alert", t("sessions.create.invalid_credentials")
    assert_select "div.flash[style]", 0
    assert_select "div.flash--notice", 0
  end

  test "the flash notice is a div.flash--notice with the exact message and no inline style (DSY-22)" do
    post passwords_path, params: { email_address: @one.email_address }
    follow_redirect!

    assert_select "main#conteudo > div.flash.flash--notice", t("passwords.create.instructions_sent")
    assert_select "div.flash[style]", 0
    assert_select "div.flash--alert", 0
  end

  test "the layout links the app stylesheet (DSY-03)" do
    get root_path

    assert_select "head link[rel=stylesheet]"
  end
end
