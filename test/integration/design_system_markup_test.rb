require "test_helper"

# Accessibility markup of the design system on the rendered pages
# (DSY-03, DSY-10, DSY-19 to DSY-22).
class DesignSystemMarkupTest < ActionDispatch::IntegrationTest
  include ProductionErrorPagesHelper

  setup { @one = users(:one) }

  def t(key) = I18n.t(key)

  # Main navigation in order, as [label, path]. Library before crypt: user decision of 2026-12-14.
  # Signed out, the account group ends the bar with Entrar and Cadastrar (TAI-17, TAI-21); signed
  # in, Minha coleção and Meus decks follow Decks Vencedores as bar links (TAI-28) and the account
  # dropdown ends it with them again and Perfil (TAI-21), still links of body > nav.
  def main_links(authenticated:)
    links = [
      [ t("app.name"), root_path ],
      [ t("layouts.application.library"), cards_path(kind: "library") ],
      [ t("layouts.application.crypt"), cards_path(kind: "crypt") ],
      [ t("layouts.application.precons"), precons_path ],
      [ t("layouts.application.top_twda"), twda_decks_path ]
    ]
    personal = [ [ t("layouts.application.collection"), collection_path ], [ t("layouts.application.decks"), decks_path ] ]
    links += [ *personal, *personal, [ t("layouts.application.profile"), account_path ] ] if authenticated
    links += [ [ t("layouts.application.sign_in"), new_session_path ], [ t("layouts.application.sign_up"), new_registration_path ] ] unless authenticated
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

  test "LAY-42 the footer credits the KRCG svg icons under Dark Pack and keeps the copyright" do
    get root_path

    assert_select ".rd-legal a[href=?]", "https://www.paradoxinteractive.com/games/world-of-darkness/community/dark-pack-agreement"
    assert_select ".rd-legal__panel p", text: /SVGs da KRCG \(static\.krcg\.org\).*Dark Pack.*clã: fonte do KRCG/
    assert_select ".rd-legal__panel p[lang=en]", text: t("partials.legal.copyright")
    assert_select ".rd-legal__notice", text: t("partials.legal.fan_notice")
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

  test "the top bar has no Decks group label and names the winners link Decks Vencedores (DSV-05)" do
    get root_path
    # The only group in the top bar is the account one (TAI-19); no Decks group.
    assert_select "body > nav [role=group]:not([aria-label=?])", t("layouts.application.account_label"), 0
    assert_select "body > nav [role=group]", 1
    assert_select "body > nav #nav-decks", 0
    assert_equal "Decks Vencedores", t("layouts.application.top_twda")
    assert_equal "Vencedores", t("layouts.application.twda")

    sign_in_as @one
    get root_path
    # Minha coleção and Meus decks are back as bar links after Decks Vencedores (TAI-28 revokes
    # their removal by TAI-21), and the dropdown still lists Meus decks after Minha coleção.
    assert_equal [ t("layouts.application.top_twda"), t("layouts.application.collection"), t("layouts.application.decks"), nil ],
                 css_select("body > nav > a").map(&:text).values_at(4, 5, 6, 7)
    assert_equal [ t("layouts.application.collection"), t("layouts.application.decks") ],
                 css_select("body > nav #account-menu a.dropdown-item").map(&:text)
  end

  test "each main nav link marks only itself as the current page (DSY-20)" do
    sign_in_as @one

    # Perfil is not a section: a button-styled link of the dropdown footer, never current (see
    # "a page outside the nav sections" below).
    # Minha coleção and Meus decks link twice, from the bar and from the dropdown (TAI-28): both
    # links of the destination are current, no other link is.
    links = main_links(authenticated: true).reject { _2 == account_path }
    links.uniq.each do |label, path|
      get path

      count = links.count { _2 == path }
      assert_select "body > nav a[aria-current]", count
      assert_select "body > nav a[aria-current=page][href=?]", path, text: label, count:
    end
  end

  test "a subpage marks only its section in the main nav with aria-current=true (DSY-20, T13b/N1)" do
    deck = Deck.create!(user: @one, name: "Deck A")
    card = Card.create!(id: 100_001, kind: :library, name: "Seed One", card_type: "Master")
    sign_in_as @one

    # Meus decks links from the bar and the dropdown (TAI-28): both carry the section mark.
    {
      card_path(card) => [ t("layouts.application.library"), cards_path(kind: "library"), 1 ],
      deck_path(deck) => [ t("layouts.application.decks"), decks_path, 2 ],
      deck_suggestions_path(deck) => [ t("layouts.application.decks"), decks_path, 2 ]
    }.each do |page, (label, section, count)|
      get page

      assert_response :success
      assert_select "body > nav a[aria-current]", count
      assert_select "body > nav a[aria-current=true][href=?]", section, text: label, count:
    end
  end

  # --- DSV-05: the sidebar, below the top bar --------------------------------

  def compiled_css = Rails.root.join("app/assets/builds/application.css").read.gsub(/:\s+/, ":")

  test "the sidebar groups are Início, Cartas (Biblioteca, Cripta), Decks (Precons, Vencedores) and, signed in, Inventário (Minha coleção, Meus decks) (BSD-13, LRF-20)" do
    get root_path

    assert_select "body > aside#sidebar", 1 do
      assert_select "nav[aria-label=?]", t("layouts.application.sections_label"), 1
      menus = css_select(".nav.flex-column").map { |menu| menu.css("a.nav-link").map { [ _1.text, _1["href"] ] } }
      assert_equal [ [ [ t("layouts.application.home"), root_path ] ],
                     [ [ t("layouts.application.library"), cards_path(kind: "library") ], [ t("layouts.application.crypt"), cards_path(kind: "crypt") ] ],
                     [ [ t("layouts.application.precons"), precons_path ], [ t("layouts.application.twda"), twda_decks_path ] ] ], menus
      assert_select "#sidebar-cards.sidebar-heading", t("layouts.application.cards")
      assert_select "[role=group][aria-labelledby=sidebar-cards] a", 2
      assert_select "#sidebar-decks.sidebar-heading", t("layouts.application.decks_group")
      assert_select "[role=group][aria-labelledby=sidebar-decks] a", 2
      assert_select "#sidebar-inventory", 0
    end

    sign_in_as @one
    get decks_path

    assert_equal [ [ t("layouts.application.precons"), "false" ], [ t("layouts.application.twda"), "false" ] ],
                 css_select("body > aside [aria-labelledby=sidebar-decks] a").map { [ _1.text, (_1["aria-current"] == "page").to_s ] }
    assert_equal [ [ t("layouts.application.collection"), "false" ], [ t("layouts.application.decks"), "true" ], [ t("layouts.application.assistant"), "false" ] ],
                 css_select("body > aside .nav.flex-column").last.css("a").map { [ _1.text, (_1["aria-current"] == "page").to_s ] }
    assert_select "body > aside #sidebar-inventory.sidebar-heading", t("layouts.application.inventory_group")
    assert_equal %w[sidebar-cards sidebar-decks sidebar-inventory], css_select("body > aside .sidebar-heading").map { _1["id"] }
  end

  test "the sidebar shows Administração > Importar TWDA only to admin and moderator (TAI-16)" do
    @one.grant_role!("admin")
    moderator = users(:two)
    moderator.grant_role!("moderator")

    [ @one, moderator ].each do |user|
      sign_in_as user
      get root_path
      assert_select "body > aside #sidebar-admin.sidebar-heading", t("layouts.application.admin_group")
      # STRAT-23 adds Estratégias for the admin only; I4.1 adds Base de consulta for both; AST-47 adds the providers, admin only.
      assert_select "body > aside [role=group][aria-labelledby=sidebar-admin] a.nav-link", user == @one ? 4 : 2
      assert_select "body > aside [role=group][aria-labelledby=sidebar-admin] a.nav-link[href=?]", admin_twda_imports_path, t("layouts.application.twda_import")

      get admin_twda_imports_path
      assert_select "body > aside a.nav-link[aria-current=page][href=?]", admin_twda_imports_path, 1
    end

    @one.revoke_role!("admin")
    sign_in_as @one
    get root_path
    assert_select "body > aside #sidebar-admin", 0
    assert_select "body > aside a[href=?]", admin_twda_imports_path, 0
    assert_select "body > aside", text: /#{t("layouts.application.admin_group")}/, count: 0

    sign_out
    get root_path
    assert_select "body > aside #sidebar-admin", 0
    assert_select "a[href=?]", admin_twda_imports_path, 0
  end

  test "only the current destination has aria-current, in the top bar and in the sidebar, with a non-chromatic mark (BSD-19)" do
    sign_in_as @one
    get decks_path

    # Meus decks links from the bar and from the account dropdown (TAI-28): both carry the mark,
    # the only destination marked in the top bar.
    assert_select "body > nav a[aria-current]", 2
    assert_select "body > aside a[aria-current]", 1
    assert_select "body > nav > a.nav-link[aria-current=page][href=?]", decks_path, 1
    assert_select "body > nav #account-menu a.dropdown-item[aria-current=page][href=?]", decks_path
    assert_select "body > aside a.nav-link[aria-current=page][href=?]", decks_path

    marks = compiled_css.scan(/[^{}]*\.nav-link\[aria-current[^{}]*\{[^}]*\}/).grep(/border-bottom:2px solid|text-decoration:underline|::?after\{[^}]*block-size:2\.5px/)
    assert_operator marks.size, :>=, 2, "the top bar and the sidebar each mark the current link by shape, not color alone"
    assert_match(/\.user-menu \.dropdown-item\[aria-current\]\s*\{[^}]*text-decoration:underline/, compiled_css)
  end

  # LAY-01 (user, Q5: the heading's line replaces the hr); the groups stay named for orientation.
  test "the sidebar groups are separated by their heading line, with no hr and no kit markup (BSD-09)" do
    get root_path
    assert_select "body > aside hr", 0

    sign_in_as @one
    get root_path

    assert_select "body > aside nav hr", 0
    assert_select "body > aside nav [role=group][aria-labelledby]", 3
    assert_select "body > aside nav .sidebar-heading > .sidebar-heading-rule[aria-hidden=true]", 3
    assert_select LegacyKitMarkup::SEPARATOR_SELECTOR, 0
  end

  test "the sidebar is an offcanvas-start aside with a close button and a labelled nav, with no Bootstrap JS toggle (BSD-10)" do
    get root_path

    assert_select "body > aside#sidebar.offcanvas-start[data-sidebar-target=panel]" do
      assert_select ".offcanvas-header > button.btn[data-action='sidebar#close']", t("layouts.application.close_menu")
      assert_select ".offcanvas-body > nav[aria-label=?]", t("layouts.application.sections_label")
    end
    assert_select "[data-bs-toggle], [data-bs-target]", 0
    # A visitor gets no account card in the sidebar (TAI-17 amended in 9940941).
    assert_select "body > aside .account-card", 0

    # The account dropdown is opened by dropdown_controller.js, not Bootstrap's (TAI-19).
    sign_in_as @one
    get root_path
    assert_select "body > nav .dropdown[data-controller=dropdown] > button[data-action='dropdown#toggle']", 1
    assert_select "[data-bs-toggle], [data-bs-target]", 0
    assert_no_match(/import\s[^\n]*bootstrap|bootstrap\.|new Dropdown/, Rails.root.join("app/javascript/controllers/dropdown_controller.js").read)
  end

  test "the sidebar nav has 4px top and 8px side padding in the compiled CSS (TAI-31)" do
    get root_path
    assert_select "body > aside .offcanvas-body > nav.bg-body-secondary:not([style])", 1

    css = Rails.root.join("app/assets/builds/application.css").read.gsub(/\s+/, "")
    paddings = css.scan(/\.sidebar\.offcanvas-body>nav\{([^}]*)\}/).flatten.flat_map { _1.scan(/padding[^:;]*:[^;]*/) }
    assert_equal [ "padding:var(--space-1)var(--space-2)var(--space-6)" ], paddings, "top, sides, bottom; no other rule pads it"
    tokens = Rails.root.join("app/assets/stylesheets/tokens.css").read
    assert_equal %w[4px 8px 24px], %w[1 2 6].map { tokens[/--space-#{_1}:\s*([^;]+);/, 1] }
  end

  test "the top bar is a sticky navbar, never fixed, and the compiled CSS does not fix it (BSD-10)" do
    get root_path

    assert_select "body > nav.navbar.sticky-top[aria-label=?]", t("layouts.application.nav_label"), 1
    assert_select "body > nav.fixed-top, body > nav.navbar-expand, body > nav[class*=navbar-expand]", 0
    assert_empty compiled_css.scan(/[^{}]*(?:body>nav|body > nav|\.navbar|\.sticky-top)[^{}]*\{[^}]*position:fixed[^}]*\}/)
  end

  test "the menu button sits in the top bar after the brand and controls the sidebar (BSD-10) (BSD-12)" do
    get root_path

    trigger = css_select("body > nav > button.btn[data-sidebar-target=trigger]").sole
    assert_equal [ t("layouts.application.menu"), "", "sidebar", "true", "sidebar#toggle" ],
                 [ trigger["aria-label"], trigger.text.strip, trigger["aria-controls"], trigger["aria-expanded"], trigger["data-action"] ]
    assert_select "body > nav > button[data-sidebar-target=trigger] svg.icon-list[aria-hidden=true]", 1
    assert_equal [ "VTES", "button" ], [ css_select("body > nav > *").first.text.strip, css_select("body > nav > *")[1].name ]
    assert_select "body[data-controller=sidebar][data-action~='keydown.esc->sidebar#close']"
  end

  test "the skip link is the first focusable element and goes to #conteudo (BSD-20)" do
    get root_path

    assert_equal "#conteudo", first_focusable["href"]
    assert_select "body > a.visually-hidden-focusable[href='#conteudo']", t("layouts.application.skip_link")
    assert_select "main#conteudo"
  end

  test "the served HTML has no offcanvas-md, so without JS the sidebar stays in the flow; the controller and the scrim are in place (BSD-21) (BSD-22)" do
    get root_path

    assert_select ".offcanvas-md", 0
    assert_select "body[data-controller=sidebar] > aside[data-sidebar-target=panel]"
    assert_select "[data-sidebar-target=trigger][data-action='sidebar#toggle']", 1
    controller = Rails.root.join("app/javascript/controllers/sidebar_controller.js").read
    assert_match(/classList\.add\("offcanvas-md"\)/, controller)
    assert_match(/classList\.add\("show"\)/, controller)
    assert_match(/classList\.remove\("show"\)/, controller)
    assert_match(/body\[data-sidebar-open\] #sidebar\{box-shadow:0 0 0 100vmax/, compiled_css)
  end

  test "the sidebar controller is served by the importmap, with no build step (DSV-03, DSV-05)" do
    get root_path

    assert_includes response.body, "controllers/sidebar_controller"
  end

  test "the footer keeps the fan notice on its line and the other notices behind Créditos e direitos (DSV-14)" do
    get root_path

    assert_select "body > footer .rd-legal > p", t("partials.legal.fan_notice")
    assert_select "body > footer .rd-legal > details > summary", t("partials.legal.credits")
    assert_select "body > footer .rd-legal > details p", 2
    assert_select "body > footer .rd-legal > details p[translate=no][lang=en]", t("partials.legal.copyright")
  end

  test "a page outside the nav sections marks no main nav link as current (DSY-20)" do
    sign_in_as @one

    get account_path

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

  test "the flash alert is a div.alert.alert-danger with the exact message and no inline style (BSD-10)" do
    post session_path, params: { email_address: @one.email_address, password: "wrong" }
    follow_redirect!

    assert_select "main#conteudo > div.alert.alert-danger", t("sessions.create.invalid_credentials")
    assert_select "div.alert[style]", 0
    assert_select "div.alert-success, div.flash", 0
  end

  test "the flash notice is a div.alert.alert-success with the exact message and no inline style (BSD-10)" do
    post passwords_path, params: { email_address: @one.email_address }
    follow_redirect!

    assert_select "main#conteudo > div.alert.alert-success", t("passwords.create.instructions_sent")
    assert_select "div.alert[style]", 0
    assert_select "div.alert-danger, div.flash", 0
  end

  test "the layout links the app stylesheet (DSY-03)" do
    get root_path

    assert_select "head link[rel=stylesheet]"
  end

  # --- DSY-29: every nav is named from the locale ---------------------------

  NAV_LABEL_KEYS = %w[
    layouts.application.nav_label
    layouts.application.sections_label
    components.breadcrumb.label
    cards.results.pagination_label
    collections.show.pagination_label
    collection_imports.show.filter_label
    collection_imports.show.pagination_label
    deck_suggestions.show.pagination_label
    twda_decks.index.pagination_label
  ].freeze

  # Every nav of the page, in document order, carries exactly these labels.
  def assert_nav_labels(*keys)
    labels = css_select("nav").map { _1["aria-label"] }
    assert_equal keys.map { t(_1) }, labels
    assert labels.all?(&:present?)
    assert_equal labels.uniq, labels
  end

  def twda_deck(external_id, *cards)
    @event ||= Twda::Event.create!(identity_key: "e", name: "Evento", date: "2022-05-01")
    deck = Twda::Deck.create!(external_id:, event: @event, name: "TWDA #{external_id}")
    cards.each_with_index do |card, position|
      deck.deck_cards.create!(card:, external_card_id: card.id, kind: card.kind, count: 1, position:, printed_name: card.name)
    end
  end

  def library_card(id, name) = Card.create!(id:, kind: :library, name:, card_type: "Master")

  def printing_of(card)
    set = CardSet.find_or_create_by!(abbrev: "V5", vekn_id: 1, release_date: Date.new(2020, 11, 30))
    Printing.find_or_create_by!(card:, card_set: set)
  end

  test "the nav label keys have distinct values (DSY-29)" do
    values = NAV_LABEL_KEYS.map { t(_1) }

    assert values.all?(&:present?)
    assert_equal values.uniq, values
  end

  test "the catalog names its pagination (DSY-29)" do
    import_catalog_fixture

    stub_const(Catalog::CardSearch, :PER_PAGE, 1) { get cards_path }

    assert_nav_labels "layouts.application.nav_label", "components.breadcrumb.label", "layouts.application.sections_label", "cards.results.pagination_label"
  end

  test "the collection names its pagination (DSY-29)" do
    CollectionItem.create!(user: @one, printing: printing_of(library_card(100_001, "Abactor")), quantity: 1)
    CollectionItem.create!(user: @one, printing: printing_of(library_card(100_002, "Blood Doll")), quantity: 1)
    sign_in_as @one

    stub_const(CollectionsController, :PER_PAGE, 1) { get collection_path }

    assert_nav_labels "layouts.application.nav_label", "components.breadcrumb.label", "layouts.application.sections_label", "collections.show.pagination_label"
  end

  test "the collection import preview names its status filter and its pagination (DSY-29)" do
    printing_of(library_card(100_001, "Abactor"))
    sign_in_as @one
    post collection_import_path, params: { file: fixture_file_upload("collection_import/mixed.csv", "text/csv") }

    stub_const(CollectionImportsController, :PER_PAGE, 1) { get collection_import_path }

    assert_nav_labels "layouts.application.nav_label", "components.breadcrumb.label", "layouts.application.sections_label", "collection_imports.show.filter_label", "collection_imports.show.pagination_label"
  end

  test "the deck suggestions name their pagination (DSY-29)" do
    seed = library_card(100_001, "Seed")
    deck = Deck.create!(user: @one, name: "Deck A")
    deck.deck_cards.create!(card: seed, quantity: 1)
    twda_deck("d1", seed, library_card(100_002, "Abactor"), library_card(100_003, "Blood Doll"))
    @one.update!(prioritize_style: false)
    sign_in_as @one

    stub_const(Deck::Suggestions, :PER_PAGE, 1) { get deck_suggestions_path(deck) }

    assert_nav_labels "layouts.application.nav_label", "components.breadcrumb.label", "layouts.application.sections_label", "deck_suggestions.show.pagination_label"
  end

  test "the winning decks list names its pagination (DSY-29)" do
    twda_deck("d1")
    twda_deck("d2")

    stub_const(Twda::DeckSearch, :PER_PAGE, 1) { get twda_decks_path }

    assert_nav_labels "layouts.application.nav_label", "components.breadcrumb.label", "layouts.application.sections_label", "twda_decks.index.pagination_label"
  end

  # --- DSY-20: the selected Cripta/Biblioteca item of the main nav -----------

  test "only the selected catalog kind is marked as the current page in the main nav (DSY-20)" do
    { nil => "crypt", "library" => "library" }.each do |param, kind|
      get cards_path(kind: param)

      assert_select "body > nav a[aria-current]", 1
      assert_select "body > nav a[aria-current=page][href=?]", cards_path(kind:), text: t("layouts.application.#{kind}")
    end
  end

  # --- Tour of the minimum page list (coverage-matrix.md) --------------------

  # Pages a visitor sees, keyed by name.
  def anonymous_pages
    {
      "sessions#new" => -> { get new_session_path },
      "registrations#new" => -> { get new_registration_path },
      "passwords#new" => -> { get new_password_path },
      "passwords#edit" => -> { get edit_password_path(@one.password_reset_token) },
      "confirmations#new" => -> { get new_confirmation_path }
    }
  end

  # Pages of the signed-in user, over a catalog, a deck, a TWDA deck, a
  # collection item and a pending collection import.
  def authenticated_pages
    import_catalog_fixture
    card = Card.find(100_001)
    deck = Deck.create!(user: @one, name: "Deck A")
    deck.deck_cards.create!(card:, quantity: 1)
    twda_deck("d1", card, Card.find(200_002))
    item = CollectionItem.create!(user: @one, printing: card.printings.first, quantity: 1)
    @one.update!(prioritize_style: false)
    sign_in_as @one
    post collection_import_path, params: { file: fixture_file_upload("collection_import/mixed.csv", "text/csv") }

    {
      "home#show" => -> { get root_path },
      "accounts#show" => -> { get account_path },
      "cards#index crypt" => -> { get cards_path },
      "cards#index library" => -> { get cards_path(kind: "library") },
      "cards#show" => -> { get card_path(card) },
      "collections#show" => -> { get collection_path },
      "collection_items#edit" => -> { get edit_collection_item_path(item) },
      "collection_imports#new" => -> { get new_collection_import_path },
      "collection_imports#show" => -> { get collection_import_path },
      "decks#index" => -> { get decks_path },
      "decks#new" => -> { get new_deck_path },
      "decks#show" => -> { get deck_path(deck) },
      "decks#edit" => -> { get edit_deck_path(deck) },
      "deck_imports#new" => -> { get new_deck_import_path(deck) },
      "deck_imports#preview" => -> { post deck_import_path(deck), params: { text: "Crypt\n1x Céleste Ancien\nLibrary\n1x .44 Magnum\n" } },
      "deck_suggestions#show" => -> { stub_const(Deck::Suggestions, :PER_PAGE, 1) { get deck_suggestions_path(deck) } },
      "deck_comparisons#show" => -> { get deck_comparison_path(deck) },
      "style_profiles#show" => -> { get style_profile_path },
      "twda_decks#index" => -> { get twda_decks_path },
      "twda_decks#show" => -> { get twda_deck_path("d1") },
      "twda_deck_copies#new" => -> { get new_twda_deck_copy_path("d1") }
    }
  end

  # Renders every page of the tour and yields its name.
  def tour
    [ :anonymous_pages, :authenticated_pages ].each do |pages|
      send(pages).each do |name, request|
        request.call
        assert_response :success, name
        yield name
      end
    end
  end

  test "no page of the tour carries an inline style (DSY-23)" do
    visited = []
    tour do |name|
      assert_select "[style]", { count: 0 }, name
      visited << name
    end

    assert_equal 26, visited.size
  end

  test "a rendered search error is a p.error with role alert (DSY-23)" do
    get cards_path(regex: "1", q: "(abc", scope: "name")

    assert_select "p.error[role=alert]", 1
  end

  # --- DSY-16: at most one primary button per page ---------------------------

  # Pages with no main form: filters, row actions and destructive buttons stay secondary.
  WITHOUT_PRIMARY = [
    "accounts#show", "collections#show", "decks#index", "decks#show",
    "deck_suggestions#show", "deck_comparisons#show", "style_profiles#show", "twda_decks#show"
  ].freeze

  test "each page of the tour has one primary button on its main form, or none (DSY-16, BSD-03)" do
    visited = []
    tour do |name|
      expected = WITHOUT_PRIMARY.include?(name) ? 0 : 1
      assert_select ".btn-primary", { minimum: 0, maximum: 1 }, name
      assert_select ".btn-primary", { count: expected }, name
      visited << name
    end

    assert_equal 26, visited.size
    assert_empty WITHOUT_PRIMARY - visited
  end

  test "the deck import preview makes the confirmation the primary button (DSY-16, BSD-24)" do
    deck = Deck.create!(user: @one, name: "Deck A")
    sign_in_as @one

    post deck_import_path(deck), params: { text: "Crypt\nLibrary\n" }

    assert_select ".btn-primary", 1
    assert_select "button.btn.btn-primary[type=submit][formaction=?]", confirm_deck_import_path(deck)
  end

  test "the catalog and the card page carry their side of the game on body; other pages carry none (DSV-16)" do
    import_catalog_fixture

    { cards_path(kind: "library") => "library", cards_path(kind: "crypt") => "crypt", cards_path => "crypt",
      card_path(Card.find(100_001)) => "library", card_path(Card.find(200_002)) => "crypt" }.each do |path, kind|
      get path
      assert_select "body[data-kind=?]", kind, 1, path
    end

    [ root_path, twda_decks_path ].each do |path|
      get path
      assert_select "body[data-kind]", 0, path
    end
  end

  test "the card page offers the primary add-to-deck button only to a user with a deck (DSY-16, BSD-03)" do
    import_catalog_fixture
    card = Card.find(100_001)

    get card_path(card)
    assert_select ".btn-primary", 0

    sign_in_as @one
    get card_path(card)
    assert_select ".btn-primary", 0

    Deck.create!(user: @one, name: "Deck A")
    get card_path(card)
    assert_select "form[action=?] .btn-primary", deck_cards_path, 1
  end

  # --- BSD-44: static error pages (the contract of each status is in public_error_pages_test.rb) ----

  test "a real 404 serves the static Bootstrap page in pt-BR with the dark theme (BSD-44)" do
    sign_in_as @one

    with_production_error_pages { get deck_path(0) }

    assert_response :not_found
    assert_select "html[lang=pt-BR][data-bs-theme=dark]"
    assert_select "link[rel=stylesheet][href=?]", "/bootstrap-errors.css", 1
    assert_select "main.container .card h1", "A página que você procurava não existe."
    assert_select "a.btn.btn-primary[href=?]", "/", text: "Voltar ao início"
  end

  # Visible label tied to its field by for/id, placeholder kept (T13b, same pattern as M1).
  def assert_labeled_field(id, text)
    assert_select "label[for=?]", id, text: text
    assert_select "input##{id}[placeholder=?]", text
  end

  test "the password reset forms have visible labels tied to their fields (T13b)" do
    get new_password_path
    assert_labeled_field "email_address", t("passwords.new.email_address")

    get edit_password_path(@one.password_reset_token)
    assert_labeled_field "password", t("passwords.edit.password")
    assert_labeled_field "password_confirmation", t("passwords.edit.password_confirmation")
  end

  test "catalog filters are labelled chip groups and the icons are decorative (BSD-08)" do
    clan = Clan.create!(name: "Brujah")
    discipline = Discipline.create!(abbrev: "ani", name: "Animalism")
    vampire = Card.create!(id: 100_090, kind: :crypt, name: "Vampiro", card_type: "Vampire")
    CardClan.create!(card: vampire, clan:)
    CardDiscipline.create!(card: vampire, discipline:, level: CardDiscipline::LEVELS.first)
    get cards_path(kind: "crypt")

    assert_select "fieldset.filters > legend", text: t("cards.search_form.attributes")
    assert_select "fieldset.filter-group > legend", text: t("cards.search_form.clans")
    assert_select "fieldset.filter-group .card-body input.btn-check[type=checkbox][name='clans[]'][value=?] + label.btn[for]", clan.name
    assert_select "fieldset.filter-group .card-body label.btn span.icon.icon--clan[aria-hidden=true]"
    assert_select "fieldset.filter-group .card-body label.btn svg.icon-krcg--discipline[aria-hidden=true]"
    assert_select "body > footer", text: /Dark Pack/
  end

  test "the catalog uses Bootstrap: fieldset cards, btn-check chips, labelled fields, buttons and pagination (DSV-08, BSD-24)" do
    import_catalog_fixture

    stub_const(Catalog::CardSearch, :PER_PAGE, 1) { get cards_path(kind: "crypt") }

    assert_select "fieldset.card.filter-group > legend.card-header", text: t("cards.search_form.sects")
    assert_select "fieldset.filter-group > .card-body > input.btn-check[type=checkbox][name='sects[]'][value=any][checked]", 1
    assert_select "fieldset.filter-group > .card-body > input.btn-check[type=checkbox][name='sects[]']:not([checked])"
    assert_select "fieldset.filter-group > .card-body > input.btn-check[type=radio][name=set_mode][checked]", 1
    assert_select "label.form-label[for=q] + input.form-control#q[type=search][name=q]"
    assert_select "label.form-label[for=scope] + select.form-select#scope[name=scope]"
    assert_select "button.btn.btn-primary[type=submit]", text: t("cards.search_form.submit")
    assert_select "a.btn.btn-secondary[href=?]", cards_path(kind: "crypt"), text: t("cards.search_form.clear")
    assert_select "nav[aria-label=?] ul.pagination li.page-item a.page-link", t("cards.results.pagination_label"), text: t("cards.results.next")
  end

  test "TWDA, decks, the collection and its import use Bootstrap: cards, fields, buttons, tabs and pagination (DSV-08, BSD-24, BSD-07)" do
    pages = authenticated_pages

    pages["twda_decks#index"].call
    assert_select "div.card.filter-bar.filter-box", 2
    assert_select "label.form-label[for=q] + input.form-control#q[type=search][name=q]"
    assert_select "label.form-label[for=year] + select.form-select#year[name=year]"
    assert_select "button.btn.btn-primary[type=submit]", text: t("twda_decks.index.submit")
    assert_select "a.btn.btn-secondary[href=?]", twda_decks_path, text: t("twda_decks.index.clear")

    pages["decks#show"].call
    assert_select "div.d-flex.flex-wrap.gap-2 a.btn.btn-secondary.btn-sm", text: t("decks.show.edit")
    assert_select "div.d-flex.flex-wrap.gap-2 button.btn.btn-danger.btn-sm[type=button][data-bs-toggle=modal][data-bs-target='#delete-deck-modal']", text: t("decks.show.delete")
    assert_select "#delete-deck-modal.modal form.button_to button.btn.btn-danger", text: t("decks.delete_modal.confirm")
    assert_select "li.deck-line form.button_to button.btn.btn-secondary.btn-sm[type=submit][aria-label=?]", t("decks.line_controls.decrease")
    assert_select "li.deck-line form.button_to button.btn.btn-secondary.btn-sm[type=submit][aria-label=?]", t("decks.line_controls.increase")
    assert_select "li.deck-line form.button_to[data-turbo-confirm=?] button.btn.btn-danger", t("decks.line_controls.confirm_remove")

    pages["collections#show"].call
    assert_select ".collection-item-actions a.btn.btn-secondary.btn-sm", text: t("collections.show.edit")
    assert_select ".collection-item-actions form.button_to[data-turbo-confirm=?] button.btn.btn-danger.btn-sm", t("collections.show.confirm_remove"), text: t("collections.show.remove")

    pages["collection_imports#show"].call
    assert_select "nav[aria-label=?] > .nav.nav-tabs > a.nav-link", t("collection_imports.show.filter_label"), CollectionImportsController::STATUSES.size
    assert_select "nav .nav-tabs a.nav-link.active[aria-current=page]", 1
    assert_select "nav .nav-tabs [role=tab]", 0
    assert_select "form[action=?] button.btn.btn-primary", confirm_collection_import_path, 1
  end

  test "the deck import, the deck suggestions and the card page send their forms through Bootstrap buttons (DSV-08, BSD-24)" do
    pages = authenticated_pages
    submit = "button.btn.btn-%s[type=submit]"

    pages["deck_imports#new"].call
    assert_select format(submit, "primary"), text: t("deck_imports.new.submit")

    pages["deck_imports#preview"].call
    assert_select format(submit, "secondary"), text: t("deck_imports.preview.refresh")
    assert_select "#{format(submit, 'primary')}[formaction]", text: t("deck_imports.preview.confirm")

    pages["deck_suggestions#show"].call
    assert_select "#{format(submit, 'secondary')}:not([name])", text: t("deck_suggestions.show.submit")
    assert_select "noscript #{format(submit, 'secondary')}:not([name])", text: t("deck_suggestions.show.save_style")

    pages["cards#show"].call
    assert_select "form[action=?] button.btn.btn-primary[type=submit]", deck_cards_path, text: t("cards.deck_form.add")
    assert_select "tbody tr form button.btn.btn-secondary.btn-sm[type=submit]", text: t("cards.printings.add")
  end

  ICON_TOUR_PAGES = [ "cards#index crypt", "cards#index library", "cards#show", "decks#index", "decks#new", "decks#show",
                      "decks#edit", "deck_imports#new", "deck_imports#preview", "deck_suggestions#show", "twda_decks#index",
                      "twda_decks#show", "twda_deck_copies#new" ].freeze
  # Action buttons of design.md (TAI-29): .btn, submits and the button of button_to; not the filter chips
  # (label.btn), .btn-close, .page-link or .nav-link.
  ACTION_BUTTONS = "main .btn:not(label):not(.btn-close):not(.page-link):not(.nav-link), main input[type=submit], main form.button_to button"

  test "every action button on the cards, decks and TWDA pages carries an aria-hidden svg and an accessible name (TAI-29)" do
    families = Hash.new(0)
    visited = authenticated_pages.slice(*ICON_TOUR_PAGES).map do |name, request|
      request.call
      assert_response :success, name
      assert_select "main input[type=submit]", { count: 0 }, name

      css_select(ACTION_BUTTONS).each do |button|
        label = button["aria-label"].presence || button.text.strip
        icon = button.element_children.first
        assert_equal "svg", icon&.name, "#{name}: #{button.to_html}"
        assert_equal "true", icon["aria-hidden"], "#{name}: #{label}"
        assert_match(/\Aicon icon-[a-z0-9-]+\z/, icon["class"], "#{name}: #{label}")
        assert_predicate label, :present?, "#{name}: #{button.to_html}"
        family = if button.name == "a" then :link
        elsif button.ancestors("form.button_to").any? then :button_to
        else :submit
        end
        families[family] += 1
      end
      name
    end

    assert_equal ICON_TOUR_PAGES, visited
    assert_equal %i[button_to link submit], families.keys.sort, families.inspect
  end

  test "every action button of the tour carries an aria-hidden svg and an accessible name, and no submit is an input (TAI-29)" do
    check = lambda do |name|
      assert_select "input[type=submit]", { count: 0 }, name
      css_select(ACTION_BUTTONS).each do |button|
        label = button["aria-label"].presence || button.text.strip
        icon = button.element_children.first
        assert_equal "svg", icon&.name, "#{name}: #{button.to_html}"
        assert_equal "true", icon["aria-hidden"], "#{name}: #{label}"
        assert_match(/\Aicon icon-[a-z0-9-]+\z/, icon["class"], "#{name}: #{label}")
        assert_predicate label, :present?, "#{name}: #{button.to_html}"
      end
    end
    visited = []
    tour do |name|
      check.(name)
      visited << name
    end

    @one.grant_role!("admin")
    get admin_twda_imports_path
    assert_response :success
    assert_select "main form button[type=submit]", 1
    check.("admin/twda_imports#index")

    assert_equal 26, visited.size
  end

  test "an icon-only action has title and aria-label (TAI-29)" do
    icon_only = []
    tour do |name|
      css_select(".btn:not(label):not(.btn-close):not(.page-link):not(.nav-link), form.button_to button").each do |button|
        next if button.text.strip.present?

        assert_equal "svg", button.element_children.first&.name, "#{name}: #{button.to_html}"
        assert_predicate button["title"], :present?, "#{name}: #{button.to_html}"
        assert_predicate button["aria-label"], :present?, "#{name}: #{button.to_html}"
        icon_only << name
      end
    end

    assert_equal 26, icon_only.uniq.size
  end

  OLD_KIT = LegacyKitMarkup::SELECTOR

  test "the catalog and the card page carry no kit markup, keep data-kind and unique ids, and list in a .table (BSD-24)" do
    import_catalog_fixture
    card = Card.find(100_001)
    Deck.create!(user: @one, name: "Deck A")
    sign_in_as @one

    { cards_path => "crypt", cards_path(kind: "library") => "library", card_path(card) => "library" }.each do |path, kind|
      stub_const(Catalog::CardSearch, :PER_PAGE, 1) { get path }

      assert_select OLD_KIT, { count: 0 }, path
      assert_select "body[data-kind=?]", kind, 1, path
      assert_select "main table.table.table-hover", { minimum: 1 }, path
      ids = css_select("[id]").map { _1["id"] }
      assert_equal ids.uniq, ids, path
    end
  end

  S7_PAGES = %w[twda_decks#index twda_decks#show twda_deck_copies#new decks#index decks#new decks#edit decks#show
                deck_imports#new deck_imports#preview deck_comparisons#show deck_suggestions#show style_profiles#show].freeze

  test "the TWDA, deck, import, comparison, suggestion and style pages carry no kit markup and list in a .table (BSD-24)" do
    pages = authenticated_pages

    S7_PAGES.each do |name|
      pages.fetch(name).call
      assert_response :success, name
      assert_select OLD_KIT, { count: 0 }, name
    end

    { "decks#index" => 1, "deck_imports#preview" => 2, "deck_comparisons#show" => 1, "deck_suggestions#show" => 1 }.each do |name, tables|
      pages.fetch(name).call
      assert_select "main table", tables, name
      assert_select "main table.table.table-hover", tables, name
    end

    pages.fetch("decks#show").call
    assert_select "main table", 0
    assert_select "main li.deck-line", minimum: 1
  end

  test "the winning decks and the deck suggestions paginate with a labelled ul.pagination (BSD-11)" do
    twda_deck("d1")
    twda_deck("d2")
    stub_const(Twda::DeckSearch, :PER_PAGE, 1) { get twda_decks_path }
    assert_select "nav[aria-label=?] > ul.pagination > li.page-item > a.page-link[href=?]",
      t("twda_decks.index.pagination_label"), twda_decks_path(page: 2), text: t("twda_decks.index.next")
    assert_select "ul.pagination a.page-link", 1

    seed = library_card(100_001, "Seed")
    deck = Deck.create!(user: @one, name: "Deck A")
    deck.deck_cards.create!(card: seed, quantity: 1)
    twda_deck("d3", seed, library_card(100_002, "Abactor"), library_card(100_003, "Blood Doll"), library_card(100_004, "Conditioning"))
    @one.update!(prioritize_style: false)
    sign_in_as @one
    stub_const(Deck::Suggestions, :PER_PAGE, 1) { get deck_suggestions_path(deck, page: 2) }
    assert_select "nav[aria-label=?] > ul.pagination > li.page-item > a.page-link", t("deck_suggestions.show.pagination_label"), 2
    assert_select "ul.pagination a.page-link", text: t("deck_suggestions.show.previous")
    assert_select "ul.pagination a.page-link", text: t("deck_suggestions.show.next")
  end

  test "no page of the tour serves kit markup: no old class, slot attribute or components partial (BSD-24)" do
    visited = []
    tour do |name|
      LegacyKitMarkup::BODY_PATTERNS.each { assert_no_match(_1, response.body, name) }
      assert_select OLD_KIT, { count: 0 }, name
      visited << name
    end

    assert_equal 26, visited.size
  end

  test "every password field has a visible label tied to its id (BSD-20)" do
    { new_session_path => %w[password], new_registration_path => %w[user_password user_password_confirmation],
      edit_password_path(@one.password_reset_token) => %w[password password_confirmation] }.each do |path, ids|
      get path

      assert_select "input[type=password]", ids.size, path
      ids.each do |id|
        assert_select "label.form-label[for=?]:not(.visually-hidden)", id, { count: 1, text: /\S/ }, path
        assert_select "input.form-control[type=password]##{id}", 1, path
      end
    end
  end

  test "the footer carries the Dark Pack seal, the fan notice, the KRCG credit and the English rights notice (DSV-14)" do
    get root_path

    assert_select "body > footer .rd-legal" do
      assert_select "a[href=?][target=_blank][rel~=noopener][aria-label='Dark Pack']",
        "https://www.paradoxinteractive.com/games/world-of-darkness/community/dark-pack-agreement" do
        assert_select "img[src='/img/dark-pack.png'][alt='Dark Pack']"
      end
      assert_select "p", text: t("partials.legal.fan_notice")
      assert_select "p", text: /\AFan made, gratuito e sem fins comerciais\. O VTES não é material oficial/
      assert_select "p", text: /não tem vínculo com a Paradox Interactive nem com a Black Chantry Productions\. Imagens das cartas e ícones de clã: KRCG\./
      assert_select "p", text: /Ícones de disciplinas e tipos de carta: SVGs da KRCG.*Ícones de clã: fonte do KRCG/
      assert_select "p[translate=no][lang=en]", text: /\APortions of the materials are the copyrights and trademarks of Paradox Interactive AB, and are used with permission\. All rights reserved\./
    end
    assert_predicate Rails.root.join("public/img/dark-pack.png"), :file?
  end

  # --- LAY-49 / LAY-51: no crimson on corrections, own fill on destructive strategy buttons ----

  def corrected_pages
    reset_strategy_config!
    deck = Deck.create!(user: @one, name: "Bleeder")
    deck.replace_lines!(bleed_deck_quantities)
    deck.update_columns(strategy_state: "classified", auto_strategy_id: strategy("bleed").id)
    Strategy::Correction.set!(deck, "vote", actor: @one)
    @one.grant_role!("admin")
    twda_deck("d1")
    twda = Twda::Deck.find_by!(external_id: "d1")
    Strategy::Correction.set!(twda, "vote", actor: @one)
    sign_in_as @one
    [ deck_path(deck), twda_deck_path("d1"), admin_strategies_path ]
  end

  test "LAY-49 a classified deck, a TWDA deck as admin and the strategies index render no .btn-primary" do
    corrected_pages.each do |path|
      get path
      assert_response :success
      assert_select ".btn-primary", 0, path
    end
  end

  test "LAY-51 both strategy corrections use .btn-danger for Remover and keep no outline classes" do
    deck_path_, twda_path, _ = corrected_pages
    [ deck_path_, twda_path ].each do |path|
      get path
      assert_select "form[method=post] button.btn.btn-danger", { minimum: 1 }, path
      assert_select ".btn-outline-danger", 0, path
    end
  end

  # --- LAY-46 / LAY-50 / LAY-54 / LAY-55: filled buttons everywhere ----------

  test "LAY-46 no btn-outline-* class in the markup sources and btn-link only on the account menu trigger" do
    files = %w[app/views app/shared app/helpers app/javascript].flat_map { Dir[Rails.root.join(_1, "**/*").to_s] }.select { File.file?(_1) }
    assert_operator files.size, :>, 50
    outline = files.select { File.read(_1).match?(/btn-outline-/) }
    assert_empty outline, "btn-outline-* in #{outline}"
    links = files.select { File.read(_1).match?(/btn-link\b/) }.map { _1.delete_prefix("#{Rails.root}/") }
    assert_equal [ "app/shared/partials/_account_menu.html.erb" ], links
    assert_includes File.read(Rails.root.join("app/shared/partials/_account_menu.html.erb")), "btn btn-link nav-link"
  end

  test "LAY-50 the former ghost and transparent actions render .btn-secondary keeping destination, icon and name" do
    sign_in_as @one
    get cards_path
    assert_select "a.btn.btn-secondary[href^=?]", cards_path, text: t("cards.search_form.clear")
    assert_select "a.btn.btn-secondary svg[aria-hidden=true]", minimum: 1
    get twda_decks_path
    assert_select "a.btn.btn-secondary[href=?]", twda_decks_path, text: t("twda_decks.index.clear")
    get decks_path
    assert_select "a.btn.btn-secondary[href=?]", style_profile_path, text: t("decks.index.style_profile")
    assert_select "a.btn.btn-secondary[href=?] svg[aria-hidden=true]", style_profile_path
    get new_deck_path
    assert_select "a.btn.btn-secondary[href=?]", decks_path, text: t("decks.form.cancel")
    assert_select "a.btn.btn-secondary[href=?] svg[aria-hidden=true]", decks_path
    get collection_path
    assert_select "a.btn.btn-secondary[href=?]", new_collection_import_path
    assert_select "button.btn.btn-secondary.sidebar-trigger[aria-label=?][title=?]", t("layouts.application.menu"), t("layouts.application.menu")
    assert_select "form.button_to[action=?] button.btn.btn-secondary", session_path, text: t("layouts.application.sign_out")
  end

  test "LAY-54 navbar, sidebar and text links stay unfilled and keep aria-current" do
    sign_in_as @one
    get decks_path
    assert_select "body > nav a.nav-link, #sidebar a.nav-link" do |links|
      assert_operator links.size, :>, 0
      links.each { assert_not_includes _1["class"].to_s.split, "btn-secondary" }
    end
    assert_select "#sidebar a.nav-link[aria-current=page]", minimum: 1
    assert_select "body > nav .btn.btn-link.nav-link", 1
    assert_select "body > nav .btn-link.btn-secondary", 0
  end

  test "LAY-55 Meu estilo and Cancelar are filled neutral buttons although the captures draw them outlined" do
    sign_in_as @one
    get decks_path
    assert_select "a.btn.btn-secondary[href=?]", style_profile_path, text: t("decks.index.style_profile")
    get new_deck_path
    assert_select "a.btn.btn-secondary[href=?]", decks_path, text: t("decks.form.cancel")
    assert_select ".btn-outline-secondary, .btn-outline-danger", 0
  end

  test "LAY-56 the totals of /collection and /decks carry no border-secondary or text-body and use the badge tokens" do
    sign_in_as @one
    [ [ collection_path, ".collection-total" ], [ decks_path, ".decks-total" ] ].each do |path, selector|
      get path
      assert_select "#{selector}.badge.deck-badge", 1, path
      assert_select "#{selector}.border-secondary, #{selector}.text-body", 0, path
    end
    css = compiled_css
    assert_match(/\.badge\.deck-badge[^{]*\{[^}]*border:1px solid var\(--selected-border\)[^}]*background:var\(--selected-bg\)[^}]*color:var\(--accent-primary\)/, css)
  end

  test "LAY-48 the Histórico summary keeps its down arrow and stays closed, and the card Sair keeps its accessible name" do
    _, twda_path, = corrected_pages
    get twda_path
    assert_select "details.twda-strategy-history:not([open]) > summary svg.icon-chevron-down[aria-hidden=true]", 1
    assert_select "details.twda-strategy-history[open]", 0
    get decks_path
    assert_select "button.account-card__logout-btn", minimum: 1
  end
end
