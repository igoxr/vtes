require "test_helper"

# Sign in and out from the top bar and the sidebar account card (TAI-17, TAI-18, TAI-19), the
# card's avatar and design (TAI-23, TAI-25), and the sidebar's Inventário group (TAI-20). The
# top bar keeps its "Conta" group until S11; a visitor has no card.
class AccountNavTest < ActionDispatch::IntegrationTest
  include AvatarHelper

  setup { @one = users(:one) }

  def t(key) = I18n.t(key)

  def since(user) = I18n.t("layouts.application.member_since", date: I18n.l(user.created_at.to_date, format: :month_year))

  # The top bar's "Conta" group and the sidebar's account card, each a labelled group.
  TOP = "body > nav".freeze
  CARD = "body > aside nav".freeze
  PLACES = [ TOP, CARD ].freeze

  def account_group(place)
    css_select("#{place} [role=group][aria-label='#{t("layouts.application.account_label")}']").sole
  end

  # The card is the sidebar nav's first element, right before the Início menu.
  def assert_card_above_home
    first, second = css_select("body > aside nav").sole.element_children.first(2)
    assert_includes first.classes, "account-card"
    assert_equal [ [ t("layouts.application.home"), root_path ] ], second.css("a").map { [ _1.text, _1["href"] ] }
  end

  test "a signed-in user sees the name and Sair in the top bar and, above Início, the sidebar card with initials, name, role and Membro desde (TAI-17)" do
    sign_in_as @one
    get root_path

    top = account_group(TOP)
    assert_equal [ @one.username ], top.css("span").map(&:text)
    assert_equal [ [ session_path, t("layouts.application.sign_out") ] ],
                 top.css("form.button_to").map { [ _1["action"], _1.at_css("button").text ] }
    assert_empty top.css("a")

    assert_card_above_home
    card = account_group(CARD)
    assert_equal "UO", card.css("span.avatar-initials.rounded-circle[aria-hidden=true]").sole.text
    assert_equal [ @one.username, "Usuário", since(@one) ], card.css(".account-card-identity > span").map(&:text)
    assert_match(/\AMembro desde \p{Ll}+ de \d{4}\z/, since(@one))
    assert_includes card.at_css(".account-card-name").classes, "fw-semibold"
    assert_equal [ [ session_path, t("layouts.application.sign_out") ] ],
                 card.css("form.button_to").map { [ _1["action"], _1.at_css("button").text ] }
    assert_empty card.css("a, img")

    { "moderator" => "Moderador", "admin" => "Administrador" }.each do |role, label|
      @one.grant_role!(role)
      get root_path
      assert_equal [ @one.username, label, since(@one) ], account_group(CARD).css(".account-card-identity > span").map(&:text), role
    end

    css = Rails.root.join("app/assets/builds/application.css").read.gsub(/\s+/, "")
    assert_match(/\.account-card\{display:flex;align-items:center;[^}]*background:var\(--bg-canvas\)/, css)
    assert_match(/\.avatar-initials\{[^}]*inline-size:2\.5rem;block-size:2\.5rem;/, css)
  end

  test "a visitor sees no account card and no Entrar or Cadastrar in the sidebar, only in the top bar (TAI-17)" do
    get root_path

    group = account_group(TOP)
    assert_equal [ [ t("layouts.application.sign_in"), new_session_path ], [ t("layouts.application.sign_up"), new_registration_path ] ],
                 group.css("a").map { [ _1.text, _1["href"] ] }
    assert_empty group.css("form, button")
    assert_select "form.button_to[action=?]", session_path, 0

    assert_select "body > aside .account-card, body > aside [role=group][aria-label=?]", t("layouts.application.account_label"), 0
    assert_select "body > aside .avatar-initials, body > aside .avatar-photo, body > aside .account-card-identity", 0
    assert_select "body > aside a[href=?], body > aside a[href=?]", new_session_path, new_registration_path, 0
    first = css_select("body > aside nav").sole.element_children.first
    assert_equal [ [ t("layouts.application.home"), root_path ] ], first.css("a").map { [ _1.text, _1["href"] ] }
  end

  test "the sidebar card shows the 40x40 photo when attached and the initials otherwise (TAI-25)" do
    sign_in_as @one
    get root_path
    card = account_group(CARD)
    assert_equal "UO", card.css("span.avatar-initials").sole.text
    assert_empty card.css("img")

    attach_avatar(@one)
    get root_path
    card = account_group(CARD)
    photo = card.css("img.avatar-photo.rounded-circle").sole
    assert_equal [ account_avatar_path(:sidebar), "", "40", "40" ], [ photo["src"], photo["alt"], photo["width"], photo["height"] ]
    assert_not_includes photo["src"], "active_storage"
    assert_empty card.css(".avatar-initials")
    assert_equal photo, card.element_children.first, "the photo opens the card row"

    @one.avatar.attachment.destroy!
    force_avatar(@one, io: file_fixture("not_an_image.png").open)
    get root_path
    card = account_group(CARD)
    assert_empty card.css("img")
    assert_equal "UO", card.css("span.avatar-initials[aria-hidden=true]").sole.text

    css = Rails.root.join("app/assets/builds/application.css").read.gsub(/\s+/, "")
    assert_match(/\.avatar-photo\{[^}]*object-fit:cover/, css)
    assert_match(/\.account-card\.avatar-photo\{inline-size:2\.5rem;block-size:2\.5rem;?\}/, css)
  end

  test "the sidebar card follows the project design system, with no AdminLTE classes, inline style or adornments (TAI-23)" do
    sign_in_as @one
    get root_path
    card = account_group(CARD)

    assert_empty card.css("[style], svg, i, .bi, [class*=fa-]")
    assert_empty card.css(".user-header, .user-body, .user-footer, .img-circle, .elevation-2, .btn-danger, .btn-outline-danger")
    assert_equal %w[account-card], card.classes
    assert_no_match(/\b(atrás|ago|horas?|minutos?)\b/i, card.text)
    assert_equal %w[account-card-name account-card-role account-card-since], card.css(".account-card-identity > span").map { _1.classes.first }

    css = Rails.root.join("app/assets/builds/application.css").read.gsub(/\s+/, "")
    rule = css[/\.account-card\{[^}]*\}/]
    assert_match(/background:var\(--bg-canvas\)/, rule)
    assert_match(/border:1pxsolidvar\(--border-subtle\)/, rule)
    assert_match(/border-radius:var\(--radius-md\)/, rule)
  end

  test "Sair in either place sends a CSRF-protected DELETE to the session, outlined in gray, and ends it (TAI-18)" do
    previous = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = true

    PLACES.each do |place|
      sign_in_as @one
      get root_path

      form = account_group(place).css("form.button_to[action='#{session_path}']").sole
      assert_equal "post", form["method"], place
      assert_equal "delete", form.at_css("input[name=_method]")["value"], place
      assert_equal %w[btn btn-outline-secondary btn-sm], form.at_css("button").classes, place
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

      # A visitor has no sidebar card (TAI-17 amended in 9940941): only the top bar's group.
      (signed_in ? PLACES : [ TOP ]).each do |place|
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

  test "Inventário lists Minha coleção then Meus decks between Decks and Administração, only signed in (TAI-20)" do
    get root_path
    assert_select "body > aside #sidebar-inventory", 0
    assert_select "body > aside a[href=?]", collection_path, 0
    assert_select "body > aside a[href=?]", decks_path, 0

    @one.grant_role!("admin")
    sign_in_as @one
    get decks_path

    assert_equal %w[sidebar-cards sidebar-decks sidebar-inventory sidebar-admin], css_select("body > aside .sidebar-heading").map { _1["id"] }
    assert_select "body > aside #sidebar-inventory.sidebar-heading", t("layouts.application.inventory_group")
    assert_equal [ t("layouts.application.precons"), t("layouts.application.twda") ],
                 css_select("body > aside [aria-labelledby=sidebar-decks] a").map(&:text)
    assert_equal [ [ t("layouts.application.collection"), collection_path, nil ], [ t("layouts.application.decks"), decks_path, "page" ] ],
                 css_select("body > aside .nav.flex-column[role=group][aria-labelledby=sidebar-inventory] a.nav-link").map { [ _1.text, _1["href"], _1["aria-current"] ] }

    @one.revoke_role!("admin")
    get collection_path
    assert_equal %w[sidebar-cards sidebar-decks sidebar-inventory], css_select("body > aside .sidebar-heading").map { _1["id"] }
    assert_select "body > aside [aria-labelledby=sidebar-inventory] a[aria-current=page][href=?]", collection_path, 1
  end
end
