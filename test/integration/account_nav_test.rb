require "test_helper"

# Sign in and out from the top bar's account dropdown and the sidebar account card (TAI-17,
# TAI-18, TAI-19, TAI-21, TAI-22), their avatar and design (TAI-23, TAI-25), and the sidebar's
# Inventário group (TAI-20). A visitor has no card and no dropdown: only Entrar and Cadastrar, in
# the top bar's "Conta" group.
class AccountNavTest < ActionDispatch::IntegrationTest
  include AvatarHelper

  setup { @one = users(:one) }

  def t(key, **) = I18n.t(key, **)

  def since(user) = I18n.t("layouts.application.member_since", date: I18n.l(user.created_at.to_date, format: :month_year))

  # The card's shorter "Desde Dez/26" (TAI-30, user 2026-12-19); the dropdown keeps "Membro desde".
  def since_short(user) = I18n.t("layouts.application.member_since_short", date: I18n.l(user.created_at.to_date, format: :month_year_short).upcase_first)

  # The card's Sair: icon-only, named by aria-label "Sair" and titled "Sair da conta" (TAI-30).
  def card_signout(card) = card.css("form.button_to[action='#{session_path}'] button").sole

  # The top bar's "Conta" group (visitor) and the sidebar's account card, each a labelled group;
  # signed in, the top bar holds the account dropdown instead.
  TOP = "body > nav".freeze
  CARD = "body > aside nav".freeze
  MENU = "body > nav > .dropdown.user-menu".freeze
  PLACES = [ MENU, CARD ].freeze

  def account_group(place)
    css_select("#{place} [role=group][aria-label='#{t("layouts.application.account_label")}']").sole
  end

  def menu = css_select(MENU).sole
  def toggle = menu.css("> button[data-dropdown-target=toggle]").sole
  def panel = menu.css("> #account-menu").sole

  def compiled_css = Rails.root.join("app/assets/builds/application.css").read.gsub(/\s+/, "")

  # The card is the sidebar nav's first element, right before the Início menu.
  def assert_card_above_home
    first, second = css_select("body > aside nav").sole.element_children.first(2)
    assert_includes first.classes, "account-card"
    assert_equal [ [ t("layouts.application.home"), root_path ] ], second.css("a").map { [ _1.text, _1["href"] ] }
  end

  test "a signed-in user sees the account dropdown in the top bar and, above Início, the sidebar card with initials, name, role and Membro desde (TAI-17)" do
    sign_in_as @one
    get root_path

    # The top bar's "Conta" group of S7 became the dropdown (TAI-21, emenda 9940941): the name
    # sits in the toggle and Sair in the panel; Entrar and Cadastrar are gone.
    assert_select "#{TOP} [role=group][aria-label=?]", t("layouts.application.account_label"), 0
    assert_equal @one.username, toggle.css("span.user-menu-label").sole.text
    assert_equal [ [ session_path, t("layouts.application.sign_out") ] ],
                 panel.css("form.button_to").map { [ _1["action"], _1.at_css("button").text ] }
    assert_select "#{TOP} a[href=?], #{TOP} a[href=?]", new_session_path, new_registration_path, 0

    assert_card_above_home
    card = account_group(CARD)
    assert_equal "UO", card.css("span.avatar-initials.rounded-circle[aria-hidden=true]").sole.text
    # The card says "Desde" (TAI-30) and its Sair has no visible text, only the accessible name.
    assert_equal [ @one.username, "Usuário", since_short(@one) ], card.css(".account-card-identity > span").map(&:text)
    assert_match(/\AMembro desde \p{Ll}+ de \d{4}\z/, since(@one))
    assert_match(%r{\ADesde \p{Lu}\p{Ll}{2}/\d{2}\z}, since_short(@one))
    assert_includes card.at_css(".account-card-name").classes, "fw-semibold"
    assert_equal [ [ session_path, "", t("layouts.application.sign_out") ] ],
                 card.css("form.button_to").map { [ _1["action"], _1.at_css("button").text, _1.at_css("button")["aria-label"] ] }
    assert_empty card.css("a, img")

    { "moderator" => "Moderador", "admin" => "Administrador" }.each do |role, label|
      @one.grant_role!(role)
      get root_path
      assert_equal [ @one.username, label, since_short(@one) ], account_group(CARD).css(".account-card-identity > span").map(&:text), role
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
    assert_equal [ account_avatar_path(:sidebar, v: @one.avatar.blob.checksum), "", "40", "40" ], [ photo["src"], photo["alt"], photo["width"], photo["height"] ]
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

    # The no-svg assertion is narrowed: TAI-30 makes the card's Sair an icon-only button, whose
    # aria-hidden log-out IconComponent is the only svg allowed; no other svg or icon font.
    assert_empty card.css("[style], i, .bi, [class*=fa-]")
    assert_empty card.css("svg").reject { _1.matches?(".account-card__logout-btn > svg.icon.icon-log-out[aria-hidden=true]:only-child") }
    assert_equal 1, card.css("svg").size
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

  test "Sair in the card and in the dropdown sends a CSRF-protected DELETE and ends the session (TAI-18)" do
    previous = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = true

    PLACES.each do |place|
      sign_in_as @one
      get root_path

      form = css_select(place).sole.css("form.button_to[action='#{session_path}']").sole
      assert_equal "post", form["method"], place
      assert_equal "delete", form.at_css("input[name=_method]")["value"], place
      # The card's Sair is the icon-only button of TAI-30; the dropdown keeps the gray outline.
      expected = place == CARD ? %w[btn account-card__logout-btn] : %w[btn btn-secondary btn-sm]
      assert_equal expected, form.at_css("button").classes, place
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
      # Signed in, the top bar's group became the dropdown, whose toggle carries an aria-label
      # (TAI-22): its controls are checked in the dropdown TAI-19 test below.
      [ signed_in ? CARD : TOP ].each do |place|
        controls = account_group(place).css("a, button, input:not([type=hidden]), select, textarea, [tabindex]")
        assert_not_empty controls, place
        controls.each do |control|
          assert_includes %w[a button], control.name, place
          # The card's Sair is icon-only (TAI-30): no visible text, its name is the aria-label
          # "Sair" and its title the hint; every other control keeps visible text and no aria-label.
          if control.classes.include?("account-card__logout-btn")
            assert_equal [ "", t("layouts.application.sign_out"), t("layouts.application.sign_out_title") ],
                         [ control.text.strip, control["aria-label"], control["title"] ], place
          else
            assert control.text.strip.present?, place
            assert_nil control["aria-label"], place
          end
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
    assert_equal [ [ t("layouts.application.collection"), collection_path, nil ], [ t("layouts.application.decks"), decks_path, "page" ],
                   [ t("layouts.application.assistant"), assistant_path, nil ] ],
                 css_select("body > aside .nav.flex-column[role=group][aria-labelledby=sidebar-inventory] a.nav-link").map { [ _1.text, _1["href"], _1["aria-current"] ] }

    @one.revoke_role!("admin")
    get collection_path
    assert_equal %w[sidebar-cards sidebar-decks sidebar-inventory], css_select("body > aside .sidebar-heading").map { _1["id"] }
    assert_select "body > aside [aria-labelledby=sidebar-inventory] a[aria-current=page][href=?]", collection_path, 1
  end

  test "STRAT-23 the Administração group shows Estratégias only to admins, after Importar TWDA" do
    admin_links = -> { css_select("body > aside [role=group][aria-labelledby=sidebar-admin] a.nav-link").map { [ _1.text, _1["href"] ] } }
    @one.grant_role!("admin")
    sign_in_as @one
    get root_path
    knowledge = [ t("layouts.application.knowledge"), admin_knowledge_index_path ]
    assert_equal [ [ t("layouts.application.twda_import"), admin_twda_imports_path ], knowledge, [ "Estratégias", admin_strategies_path ],
                   [ "Provedores de IA", admin_llm_providers_path ] ], admin_links.call
    get admin_strategies_path
    assert_select "body > aside a.nav-link[aria-current=page][href=?]", admin_strategies_path, 1
    sign_out

    moderator = users(:two)
    moderator.grant_role!("moderator")
    sign_in_as moderator
    get root_path
    assert_equal [ [ t("layouts.application.twda_import"), admin_twda_imports_path ], knowledge ], admin_links.call
    assert_select "a[href=?]", admin_strategies_path, 0
    sign_out

    @one.revoke_role!("admin")
    sign_in_as @one
    get root_path
    assert_select "a[href=?]", admin_strategies_path, 0
    sign_out
    get root_path
    assert_select "a[href=?]", admin_strategies_path, 0
  end

  test "the account dropdown header shows initials, name - role and Membro desde (TAI-21)" do
    sign_in_as @one
    get root_path

    header = panel.css("> .user-menu-header").sole
    assert_equal "UO", header.css("span.avatar-initials.rounded-circle[aria-hidden=true]").sole.text
    assert_equal "#{@one.username} - Usuário", header.css("p.user-menu-name").sole.text
    assert_equal since(@one), header.css("small").sole.text
    assert_equal [ [ t("layouts.application.collection"), collection_path ], [ t("layouts.application.decks"), decks_path ] ],
                 panel.css("> .user-menu-body > a.dropdown-item").map { [ _1.text, _1["href"] ] }
    footer = panel.css("> .user-menu-footer").sole
    assert_equal [ [ t("layouts.application.profile"), account_path ] ], footer.css("a").map { [ _1.text, _1["href"] ] }
    assert_equal %w[btn btn-secondary btn-sm], footer.at_css("a").classes
    assert_equal [ t("layouts.application.sign_out") ], footer.css("form.button_to[action='#{session_path}'] button").map(&:text)
    # Minha coleção and Meus decks are back in the bar (TAI-28, which revokes their removal by
    # TAI-21): the top bar links each twice, once in the bar and once in the dropdown.
    assert_select "#{TOP} > a[href=?]", collection_path, 1
    assert_select "#{TOP} > a[href=?]", decks_path, 1
    assert_select "#{TOP} a[href=?]", collection_path, 2
    assert_select "#{TOP} a[href=?]", decks_path, 2

    { "moderator" => "Moderador", "admin" => "Administrador" }.each do |role, label|
      @one.grant_role!(role)
      get root_path
      assert_equal "#{@one.username} - #{label}", panel.css(".user-menu-header p.user-menu-name").sole.text, role
    end

    sign_out
    get root_path
    assert_select "#{TOP} .user-menu, #{TOP} #account-menu, #{TOP} .avatar-initials, #{TOP} .avatar-photo", 0
    assert_select "#{TOP} a[href=?], #{TOP} a[href=?], #{TOP} a[href=?]", collection_path, decks_path, account_path, 0
    assert_select "#{TOP} form.button_to", 0
    assert_equal [ [ t("layouts.application.sign_in"), new_session_path ], [ t("layouts.application.sign_up"), new_registration_path ] ],
                 account_group(TOP).css("a").map { [ _1.text, _1["href"] ] }
    assert_no_match(/#{@one.username}|Membro desde/, css_select(TOP).sole.text)
  end

  test "the toggle keeps an accessible name and hides the visible name below xl (TAI-22)" do
    sign_in_as @one
    get root_path

    assert_equal t("layouts.application.account_menu", name: @one.username), toggle["aria-label"]
    assert_equal "Menu da conta de #{@one.username}", toggle["aria-label"]
    assert_equal "UO", toggle.css("> span.avatar-initials.rounded-circle").sole.text
    assert_equal %w[user-menu-label], toggle.css("> span:not(.avatar-initials)").sole.classes
    assert_match(/\.user-menu-label\{display:none;?\}@media\(width>=75rem\)\{\.user-menu-label\{display:inline;?\}\}/, compiled_css)
    # The card and the dropdown coexist.
    assert_select "body > aside .account-card", 1
    assert_select MENU, 1
  end

  test "the dropdown toggle announces aria-expanded, controls the menu and needs no Bootstrap JS (TAI-19)" do
    sign_in_as @one
    get root_path

    assert_equal "dropdown", menu["data-controller"]
    assert_equal %w[keydown@window->dropdown#keydown:capture click@window->dropdown#outside focusout->dropdown#focusout], menu["data-action"].split
    assert_equal [ "button", "false", "account-menu", "true", "dropdown#toggle" ],
                 [ toggle["type"], toggle["aria-expanded"], toggle["aria-controls"], toggle["aria-haspopup"], toggle["data-action"] ]
    assert_equal [ "menu", true ], [ panel["data-dropdown-target"], panel.key?("hidden") ]
    assert_not_includes panel.classes, "show"
    assert_select "[data-bs-toggle], [data-bs-target], [data-bs-popper]", 0

    panel.css("a, button, input:not([type=hidden]), select, textarea, [tabindex]").each do |control|
      assert_includes %w[a button], control.name
      assert control.text.strip.present?
      assert_nil control["tabindex"]
      assert (control.classes & %w[dropdown-item btn]).any?, control.to_html
    end
    assert_includes toggle.classes, "nav-link"

    controller = Rails.root.join("app/javascript/controllers/dropdown_controller.js").read
    assert_no_match(/import\s[^\n]*bootstrap|bootstrap\.|new Dropdown|Dropdown\.getOrCreateInstance|"data-bs-/, controller)
    assert_match(/setAttribute\("aria-expanded", "true"\)/, controller)
    assert_match(/setAttribute\("aria-expanded", "false"\)/, controller)
    assert_match(/event\.key === "Escape"\) \{\s+event\.stopPropagation\(\)\s+this\.close\(\)/, controller)
    assert_match(/this\.toggleTarget\.focus\(\)/, controller)
    assert_match(/turbo:before-cache/, controller)
    assert_includes response.body, "controllers/dropdown_controller"
    assert_match(/:is\(\.btn,[^)]*\.nav-link[^)]*\):focus-visible/, compiled_css)
  end

  test "the dropdown shows the 64x64 photo in its header and the 40x40 in the toggle when attached, and the initials otherwise (TAI-25)" do
    sign_in_as @one
    attach_avatar(@one)
    get root_path

    photo = panel.css(".user-menu-header img.avatar-photo.rounded-circle").sole
    assert_equal [ account_avatar_path(:menu, v: @one.avatar.blob.checksum), "", "64", "64" ], [ photo["src"], photo["alt"], photo["width"], photo["height"] ]
    small = toggle.css("img.avatar-photo.rounded-circle").sole
    assert_equal [ account_avatar_path(:sidebar, v: @one.avatar.blob.checksum), "", "40", "40" ], [ small["src"], small["alt"], small["width"], small["height"] ]
    assert_empty menu.css(".avatar-initials")
    assert_not_includes menu.to_html, "active_storage"

    @one.avatar.attachment.destroy!
    force_avatar(@one, io: file_fixture("not_an_image.png").open)
    get root_path
    assert_empty menu.css("img")
    assert_equal %w[UO UO], menu.css("span.avatar-initials[aria-hidden=true]").map(&:text)

    assert_match(/\.user-menu-header\.avatar-initials,\.user-menu-header\.avatar-photo\{inline-size:4rem;block-size:4rem;/, compiled_css)
    assert_match(/\.avatar-photo\{[^}]*object-fit:cover/, compiled_css)
  end

  test "the dropdown header shows the 64x64 photo when attached and has no Followers, Sales, Friends, star, message or relative time (TAI-23)" do
    sign_in_as @one
    attach_avatar(@one)
    get root_path

    assert_equal "64", panel.css(".user-menu-header img.avatar-photo").sole["width"]
    # SPEC_DEVIATION: the no-svg assertion is narrowed, and design.md's table of changed tests does not list it.
    # Reason: TAI-29 (emenda 7904cd9) gives Perfil and Sair an action icon; the only svg allowed is the
    # aria-hidden IconComponent of each footer button, and no other svg or icon font adorns the menu.
    assert_empty menu.css("[style], i, .bi, [class*=fa-]")
    assert_empty menu.css("svg").reject { _1.matches?(".user-menu-footer .btn > svg.icon[aria-hidden=true]:first-child") }
    assert_equal 2, menu.css(".user-menu-footer .btn > svg.icon").size
    assert_empty menu.css(".user-header, .user-body, .user-footer, .img-circle, .elevation-2, .btn-danger, .btn-outline-danger, .float-end")
    assert_no_match(/Followers|Sales|Friends|Seguidores|Vendas|Amigos/i, menu.text)
    assert_no_match(/\b(atrás|ago|horas?|minutos?)\b/i, menu.text)
    assert_equal %w[user-menu-header user-menu-body user-menu-footer], panel.element_children.map { _1.classes.first }
    assert_equal %w[btn btn-secondary btn-sm], panel.css(".user-menu-footer form.button_to button").sole.classes

    header = compiled_css[/\.user-menu-header\{[^}]*\}/]
    assert_match(/background:var\(--bg-canvas\)/, header)
    assert_match(/\.user-menu\.dropdown-menu\{inset-block-start:100%;inset-inline:auto0;/, compiled_css)
  end

  test "Perfil, Sair of the dropdown and Fechar menu of the sidebar carry an aria-hidden icon before their text, the accessible name (TAI-29)" do
    sign_in_as @one
    get root_path

    footer = panel.css("> .user-menu-footer").sole
    close = css_select("body > aside .offcanvas-header > button.btn.sidebar-close").sole
    buttons = { "person" => footer.css("a.btn").sole, "log-out" => footer.css("form.button_to button").sole, "x-lg" => close }
    texts = [ t("layouts.application.profile"), t("layouts.application.sign_out"), t("layouts.application.close_menu") ]

    buttons.zip(texts).each do |(icon, button), text|
      assert_equal %w[svg span], button.element_children.map(&:name), text
      assert_equal "icon icon-#{icon}", button.at_css("> svg[aria-hidden=true][focusable=false]")["class"], text
      assert_equal text, button.text
      assert_nil button["aria-label"], text
    end
    assert_match(/\.btn>svg\.icon\+span\{margin-inline-start:var\(--space-2\)/, compiled_css)
  end

  test "signed in, Minha coleção then Meus decks are top bar links and stay in the dropdown (TAI-28)" do
    sign_in_as @one
    get root_path

    bar = css_select("#{TOP} > a.nav-link").map { [ _1.text, _1["href"] ] }
    assert_equal [ [ t("layouts.application.top_twda"), twda_decks_path ], [ t("layouts.application.collection"), collection_path ],
                   [ t("layouts.application.decks"), decks_path ] ], bar.last(3)
    assert_equal css_select("#{TOP} > *").index(css_select(MENU).sole) - 1, css_select("#{TOP} > *").index(css_select("#{TOP} > a[href='#{decks_path}']").sole),
                 "Meus decks sits right before the account dropdown"
    assert_equal [ [ t("layouts.application.collection"), collection_path ], [ t("layouts.application.decks"), decks_path ] ],
                 panel.css(".user-menu-body > a.dropdown-item").map { [ _1.text, _1["href"] ] }
    assert_equal [ collection_path, decks_path, assistant_path ], css_select("body > aside [aria-labelledby=sidebar-inventory] a").map { _1["href"] }

    sign_out
    get root_path
    assert_select "#{TOP} a[href=?], #{TOP} a[href=?]", collection_path, decks_path, 0
  end

  test "the sidebar Sair is a 2rem icon-only button titled Sair da conta and labelled Sair (TAI-30)" do
    sign_in_as @one
    @one.update_column(:created_at, Time.zone.local(2026, 12, 3, 10))
    get root_path

    card = account_group(CARD)
    assert_equal %w[span div form], card.element_children.map(&:name), "avatar, identity, Sair at the end"
    assert_equal [ "UO", @one.username, "Usuário", "Desde Dez/26" ],
                 [ card.at_css("> .avatar-initials").text, *card.css(".account-card-identity > span").map(&:text) ]
    assert_equal %w[button_to account-card__logout-form], card.element_children.last.classes

    button = card_signout(card)
    assert_equal [ "Sair da conta", "Sair", "" ], [ button["title"], button["aria-label"], button.text.strip ]
    assert_equal %w[svg], button.element_children.map(&:name)
    assert_equal "icon icon-log-out", button.at_css("> svg[aria-hidden=true][focusable=false]")["class"]
    assert_equal %w[btn account-card__logout-btn], button.classes

    # The dropdown's Sair keeps its visible text with the icon (TAI-18).
    dropdown = panel.css(".user-menu-footer form.button_to button").sole
    assert_equal [ "Sair", nil, %w[svg span] ], [ dropdown.text, dropdown["aria-label"], dropdown.element_children.map(&:name) ]

    rule = compiled_css[/\.account-card__logout-btn\{[^}]*\}/]
    assert_match(/inline-size:2rem;block-size:2rem/, rule)
    assert_match(/border:1pxsolidvar\(--bs-btn-border-color\)/, rule)
    assert_match(/--bs-btn-border-color:transparent/, rule)
    assert_match(/--bs-btn-border-width:1px/, rule)
    assert_match(/--bs-btn-border-radius:var\(--radius-sm\)/, rule)
    assert_match(/--bs-btn-hover-color:var\(--text-primary\);--bs-btn-hover-bg:var\(--border-subtle\)/, rule)
    focus = compiled_css[/\.account-card__logout-btn:focus-visible\{[^}]*\}/]
    assert_equal ".account-card__logout-btn:focus-visible{color:var(--text-primary);background-color:var(--border-subtle)}", focus
    assert_match(/\.account-card__logout-form\{flex:none;margin-inline-start:auto;?\}/, compiled_css)
    # One line, as in the reference: the identity spans keep nowrap and no rule lets Desde wrap.
    assert_match(/\.account-card-identity>span\{overflow:hidden;text-overflow:ellipsis;white-space:nowrap;?\}/, compiled_css)
    assert_no_match(/#[0-9a-f]{3,8}\b|rgba?\(/i, [ rule, focus ].join, "theme tokens only, no fixed color")
    assert_match(/:is\(\.btn,[^)]*\):focus-visible/, compiled_css, "the global focus outline of .btn")
    assert_equal "8px", Rails.root.join("app/assets/stylesheets/tokens.css").read[/--radius-sm:\s*([^;]+);/, 1]
  end

  test "LAY-01 each sidebar group has its decorative 18px icon, title and fading line, in order and with no hr" do
    groups = -> do
      css_select("body > aside nav .sidebar-heading").map do |heading|
        svg = heading.at_css("> svg.icon[aria-hidden=true][width='18'][height='18']:first-child")
        assert heading.at_css("> .sidebar-heading-rule[aria-hidden=true]:last-child")
        [ heading.text.strip, svg["class"].split.last ]
      end
    end

    get root_path
    assert_equal [ [ "Cartas", "icon-book-half" ], [ "Decks", "icon-layers" ] ], groups.()
    assert_select "body > aside nav", 1
    assert_select "body > aside hr", 0

    @one.grant_role!("admin")
    sign_in_as @one
    get root_path

    assert_equal [ [ "Cartas", "icon-book-half" ], [ "Decks", "icon-layers" ], [ "Inventário", "icon-inventory" ],
                   [ "Administração", "icon-gear" ] ], groups.()
    assert_select "body > aside nav[aria-label=?]", t("layouts.application.sections_label"), 1
    assert_select "body > aside hr", 0

    [ /\.sidebar-heading\{[^}]*gap:10px;[^}]*padding:4px6px10px8px;[^}]*font-size:var\(--text-sm\);font-weight:700;letter-spacing:(0)?\.14em;text-transform:uppercase;white-space:nowrap/,
      /\.sidebar-headingsvg\.icon\{color:var\(--text-secondary\);opacity:(0)?\.85/,
      /\.sidebar-heading-rule\{flex:1;min-width:24px;height:1px;background:linear-gradient\(toright,color-mix\(insrgb,var\(--text-secondary\)32%,transparent\)0%/,
      /\.sidebar\.sidebar-group\.nav-link\{padding:10px14px10px36px/,
      /\.sidebar\.nav\{gap:var\(--space-1\)/,
      /\.sidebar\.nav-link\{[^}]*border-radius:var\(--radius-lg\)/ ].each { assert_match _1, compiled_css }
  end

  test "LAY-02 the current sidebar link keeps aria-current and fill, marked by a rounded 2.5px line under its label" do
    sign_in_as @one
    get collection_path

    assert_select "body > aside a.nav-link[aria-current]", 1
    assert_select "body > aside a.nav-link[aria-current=page][href=?] > span.sidebar-link-label", collection_path, text: "Minha coleção"
    assert_select "body > aside a.nav-link > span.sidebar-link-label", css_select("body > aside a.nav-link").size

    assert_match(/\.sidebar\.nav-link\[aria-current\]\{background:var\(--selected-bg\);color:var\(--text-primary\);font-weight:600;?\}/, compiled_css)
    assert_match(/\.sidebar\.nav-link\[aria-current\]\.sidebar-link-label::?after\{[^}]*inset-block-end:-4px;block-size:2\.5px;border-radius:var\(--radius-pill\);background:var\(--accent-primary\)/, compiled_css)
    assert_no_match(/\.sidebar\.nav-link\[aria-current\]\{[^}]*text-decoration:underline/, compiled_css)
    assert_match(/\.sidebar\.nav-link\[aria-current\]\{text-decoration:none;?\}/, compiled_css, "the page's global underline is undone in the sidebar")
  end

  test "LAY-30 the six redesigned screens keep the top bar, the sidebar and the breadcrumb" do
    assert import_catalog_fixture.success?
    event = Twda::Event.create!(identity_key: "lay30", name: "Evento", date: "2022-05-01")
    twda = Twda::Deck.create!(external_id: "lay30", event:, name: "Vencedor", player: "Ana")
    sign_in_as @one

    { precon_path("httb-psal") => precons_path, twda_deck_path(twda) => twda_decks_path, collection_path => nil,
      decks_path => nil, new_deck_path => decks_path, new_collection_import_path => collection_path }.each do |path, parent|
      get path

      assert_response :success, path
      assert_select "body > nav[aria-label=?] a[href=?]", t("layouts.application.nav_label"), decks_path, { minimum: 1 }, path
      assert_select "body > aside#sidebar nav[aria-label=?] a[href=?]", t("layouts.application.sections_label"), twda_decks_path, 1, path
      assert_select "body > aside#sidebar [role=group][aria-labelledby]", 3, path
      assert_select "body > .page-bar nav[aria-label=Trilha] a[href='/']", 1, path
      assert_select "body > .page-bar nav[aria-label=Trilha] [aria-current=page]", 1, path
      assert_select "body > .page-bar nav[aria-label=Trilha] a[href=?]", parent, 1, path if parent
    end
  end
end
