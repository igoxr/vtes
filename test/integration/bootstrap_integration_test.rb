require "test_helper"

# Bootstrap 5.3 through dartsass-rails, Propshaft and importmap (BSD-16), dark theme and token
# mapping (BSD-17), compiled focus, motion and link rules (BSD-23), unchanged routes (BSD-24)
# and the local gem install (BSD-48).
class BootstrapIntegrationTest < ActionDispatch::IntegrationTest
  STYLESHEETS = Rails.root.join("app/assets/stylesheets")
  BUILDS = Rails.root.join("app/assets/builds")

  # DEPENDENCIES of Gemfile.lock on main (c1166e2), frozen.
  MAIN_DEPENDENCIES = %w[
    bcrypt bootsnap brakeman bundler-audit capybara csv debug image_processing importmap-rails
    jbuilder kamal letter_opener pg propshaft puma rails rails-i18n rubocop-rails-omakase rubyzip
    selenium-webdriver solid_cable solid_cache solid_queue stimulus-rails thruster turbo-rails
    tzinfo-data web-console
  ].freeze

  def lockfile = Rails.root.join("Gemfile.lock").read
  def compiled = @compiled ||= BUILDS.join("application.css").read

  def lock_dependencies
    lockfile[/^DEPENDENCIES\n(.*?)\n\n/m, 1].lines.map { _1.split.first }
  end

  # Selectors of every compiled rule whose block contains the declaration, with :is() expanded.
  def selectors_with(declaration)
    compiled.scan(/([^{}]+)\{([^{}]*)\}/).select { |_, block| block.include?(declaration) }.flat_map do |selector, _|
      selector.split(/,(?![^(]*\))/).flat_map do |part|
        list = part[/:is\(([^)]*)\)/, 1]
        list ? list.split(",").map { part.sub(/:is\([^)]*\)/, _1) } : [ part ]
      end
    end
  end

  # Declarations of each compiled rule with exactly this selector, in source order.
  def blocks(selector)
    compiled.scan(/(?:^|[{}])#{Regexp.escape(selector)}\{([^{}]*)\}/).flatten
  end

  # --- BSD-16: gems, build, stylesheet and importmap ---------------------------

  test "the lockfile depends on main's gems plus exactly bootstrap, dartsass-rails and view_component (BSD-16)" do
    # mini_magick: the avatar variants' processor (twda-admin-import P4 = B), approved by the user.
    # neighbor: the pgvector column type, approved by the user (knowledge-base Q5, AD-075).
    assert_equal (MAIN_DEPENDENCIES + %w[bootstrap dartsass-rails view_component mini_magick neighbor]).sort, lock_dependencies.sort
    assert_match(/^  bootstrap \(~> 5\.3\)$/, lockfile)
    assert_match(/^    bootstrap \(5\.3\.\d+\)$/, lockfile)
  end

  test "dartsass builds application.css, mailer.css and bootstrap-errors.css into app/assets/builds (BSD-16)" do
    assert_equal({ "application.scss" => "application.css", "mailer.scss" => "mailer.css", "errors.scss" => "bootstrap-errors.css" },
                 Rails.application.config.dartsass.builds)
    assert BUILDS.join("application.css").file?
    assert BUILDS.join("mailer.css").file?
    assert BUILDS.join("bootstrap-errors.css").file?
    assert_match(/\.btn\{/, compiled)
    assert_no_match(/@import/, compiled)
  end

  test "the layout links only the application build and the importmap serves bootstrap (BSD-16)" do
    get root_path

    stylesheets = css_select("link[rel=stylesheet]").map { _1["href"] }
    assert_equal 1, stylesheets.size
    assert_match(%r{\A/assets/application-\h+\.css\z}, stylesheets.sole)

    pins = JSON.parse(css_select("script[type=importmap]").sole.text).fetch("imports")
    assert_match(%r{\A/assets/bootstrap\.min-\h+\.js\z}, pins.fetch("bootstrap"))
    assert_match(%r{\A/assets/popper-\h+\.js\z}, pins.fetch("@popperjs/core"))

    imports = Rails.root.join("app/javascript/application.js").read.scan(/^import "([^"]+)"/).flatten
    assert_operator imports.index("@popperjs/core"), :<, imports.index("bootstrap"), "bootstrap.min.js reads globalThis.Popper"
  end

  # --- BSD-17: dark theme and token mapping ----------------------------------

  test "the root carries data-bs-theme=dark on anonymous and authenticated pages (BSD-17)" do
    get root_path
    assert_select "html[lang=pt-BR][data-bs-theme=dark]"

    sign_in_as users(:one)
    get decks_path
    assert_select "html[lang=pt-BR][data-bs-theme=dark]"
  end

  test "each Sass literal with a token equals its value in tokens.css (BSD-17)" do
    tokens = STYLESHEETS.join("tokens.css").read[/:root\s*\{(.*?)\}/m, 1].scan(/--([\w-]+)\s*:\s*([^;]+);/).to_h { [ _1, _2.strip ] }
    literals = STYLESHEETS.join("_bootstrap_variables.scss").read.scan(%r{^\$([\w-]+):\s*([^;]+);\s*// --([\w-]+)$})

    assert_operator literals.size, :>=, 30
    literals.each do |variable, value, token|
      assert_equal tokens.fetch(token), value, "$#{variable} mirrors --#{token}"
    end
  end

  test "the compiled dark theme carries the canvas, the text and the accent link (BSD-17)" do
    dark = compiled.scan(/\[data-bs-theme=dark\]\{([^{}]*)\}/).flatten.join(";").gsub(/:\s+/, ":")

    assert_includes dark, "--bs-body-bg:#0a0708"
    assert_includes dark, "--bs-body-color:#f3e8d4"
    assert_includes dark, "--bs-link-color:#ff5e6f"
    assert_includes dark, "--bs-secondary-bg:#150a0d"
    assert_includes dark, "--bs-border-color:#38080f"
    assert_match(/--bs-library:#4f9f7c/, compiled.gsub(/:\s+/, ":"))
  end

  # --- BSD-23: motion, focus, outline button, links ----------------------------

  test "the compiled CSS turns motion off under prefers-reduced-motion (BSD-23)" do
    assert_match(/@media\s*\(prefers-reduced-motion:\s*reduce\)\{[^@]*\.btn\{transition:none\}/, compiled)
  end

  test "Bootstrap controls keep the 2px focus outline and the canvas halo in main (BSD-23)" do
    outlined = selectors_with("outline:2px solid var(--border-focus)")
    haloed = selectors_with("box-shadow:0 0 0 6px var(--bg-canvas)")

    %w[.btn .form-control .form-select .form-check-input .nav-link .page-link].each do |control|
      assert_includes outlined, "#{control}:focus-visible"
      assert_includes haloed, "main #{control}:focus-visible"
    end
    assert_includes outlined, ".btn-check:focus-visible+.btn"
    assert_includes haloed, "main .btn-check:focus-visible+.btn"
    assert_match(/outline-offset:2px/, compiled[/:is\(\.btn,[^{]*\{([^}]*outline:2px[^}]*)\}/, 1])
  end

  test "the neutral button reads in --text-primary on a filled border-less fill and #8a6a71 is only a border (BSD-23, LAY-49)" do
    neutral = blocks(".btn-secondary").last.to_s
    assert_includes neutral, "--bs-btn-color: var(--text-primary)"
    assert_includes neutral, "--bs-btn-bg: var(--bg-surface-hover)"
    assert_includes neutral, "--bs-btn-border-color: transparent"

    declarations = compiled.scan(/([\w-]+):\s*[^;{}]*#8a6a71/i).flatten
    assert_not_empty declarations
    assert(declarations.all? { _1.include?("border") }, "#8a6a71 outside a border: #{declarations.uniq}")
  end

  test "links in main take the on-wash ink and bar and sidebar links the secondary ink (BSD-23)" do
    main = blocks("main").join(";")
    assert_includes main, "--bs-link-color: var(--text-on-wash)"
    assert_includes main, "--bs-link-color-rgb: 255, 255, 255"
    assert_empty blocks("main .btn-link")
    assert_includes blocks(":is(body>nav,#sidebar)").join(";"), "--bs-nav-link-color: var(--text-secondary)"
  end

  # --- BSD-24: routes ---------------------------------------------------------

  test "the routes match the snapshot taken before the migration (BSD-24)" do
    routes = Rails.application.routes.routes.reject(&:internal).reject do |route|
      route.path.spec.to_s.start_with?("/rails/") || route.defaults[:controller].to_s.start_with?("view_components")
    end
    lines = routes.map { |r| [ r.verb.presence || "ANY", r.path.spec.to_s, "#{r.defaults[:controller]}##{r.defaults[:action]}" ].join(" ") }

    assert_equal file_fixture("routes_snapshot.txt").read.lines.map(&:chomp), lines
  end

  # --- BSD-48: local install ----------------------------------------------------

  test "bundler installs into vendor/bundle of the checkout, ignored by git (BSD-48)" do
    config = YAML.safe_load(Rails.root.join(".bundle/config").read)
    assert_equal "vendor/bundle", config.fetch("BUNDLE_PATH")

    vendor = Rails.root.join("vendor/bundle").to_s
    %w[bootstrap dartsass-rails view_component pg].each do |name|
      assert Gem.loaded_specs.fetch(name).full_gem_path.start_with?(vendor), "#{name} outside vendor/bundle"
    end

    ignored = Rails.root.join(".gitignore").read.lines.map(&:strip)
    assert_includes ignored, "/vendor/bundle"
    assert_includes ignored, "/.bundle"
    assert_match(/^    sass-embedded \(1\.\d+\.\d+-x86_64-linux-gnu\)$/, lockfile)
    assert_match(/^    sass-embedded \(1\.\d+\.\d+-aarch64-linux-gnu\)$/, lockfile)
  end

  test "LAY-53 chips rest neutral and the selected one takes the wine fill, accent text, weight 600 and no own outline" do
    selected = blocks(".btn-check:checked+.btn").join(";")
    assert_includes selected, "--bs-btn-active-color: var(--accent-primary)"
    assert_includes selected, "--bs-btn-active-bg: var(--selected-bg)"
    assert_includes selected, "--bs-btn-active-border-color: var(--selected-bg)"
    assert_includes selected, "font-weight:600"
    assert_includes blocks(".btn-check:not(:checked)+.btn:hover").join(";"), "border-color:rgba(0,0,0,0)"
    assert_includes blocks(".btn-check:checked+.btn:hover").join(";"), "border-color:var(--selected-bg)"
    assert_includes blocks("[data-kind] .btn-check:checked+.btn").join(";"), "--bs-btn-active-border-color: var(--kind-dark)"
    assert_includes blocks("[data-kind] .btn-check:checked+.btn:hover").join(";"), "border-color:var(--kind-dark)"
    tabs = blocks(".nav-tabs").join(";")
    assert_includes tabs, "--bs-nav-tabs-link-active-color: var(--accent-primary)"
    assert_includes tabs, "--bs-nav-tabs-link-active-border-color: var(--selected-bg)"
    assert_empty selectors_with("border-color: var(--text-secondary)").grep(/btn-check/)
  end

  # All declarations of the compiled rules with exactly this selector, `transparent` normalized.
  def declared(selector) = blocks(selector).join(";").gsub("rgba(0,0,0,0)", "transparent").gsub(/:\s+/, ":")

  test "LAY-48 each button-like control has an opaque fill and a 1px transparent or fill-colored border at rest" do
    {
      ".btn-secondary" => %w[--bs-btn-bg:var(--bg-surface-hover) --bs-btn-border-color:transparent],
      ".btn-danger" => %w[--bs-btn-bg:var(--danger-fill) --bs-btn-border-color:transparent],
      ".btn-primary" => nil,
      ".pagination" => %w[--bs-pagination-bg:var(--bg-surface-hover) --bs-pagination-border-color:transparent],
      ".nav-tabs .nav-link" => %w[background:var(--bg-surface-hover) --bs-nav-tabs-link-hover-border-color:transparent],
      ".name-suggestion" => %w[background:var(--selected-bg) border:1px\ solid\ transparent],
      ".twda-strategy-history>summary" => %w[background:var(--bg-surface-hover) border:1px\ solid\ transparent],
      ".account-card__logout-btn" => %w[--bs-btn-bg:var(--bg-surface-hover) --bs-btn-border-width:1px --bs-btn-border-color:transparent border:1px\ solid\ var(--bs-btn-border-color)],
      ".btn-check:checked+.btn" => %w[--bs-btn-active-bg:var(--selected-bg) --bs-btn-active-border-color:var(--selected-bg)]
    }.each do |selector, expected|
      next unless expected

      css = declared(selector)
      expected.each { assert_includes css, _1.delete("\\"), "#{selector} #{_1}" }
    end
    assert_includes declared(".btn-primary"), "--bs-btn-hover-border-color:var(--action-primary-hover)"
    assert_no_match(/background:\s*transparent/, declared(".account-card__logout-btn"))
  end

  test "LAY-52 the keyboard focus keeps the 2px outline, the canvas halo in main and Highlight under forced-colors" do
    focus = selectors_with("outline:2px solid var(--border-focus)")
    %w[.btn .nav-link .page-link].each { assert_includes focus, "#{_1}:focus-visible" }
    assert_includes focus, ".btn-check:focus-visible+.btn"
    assert_includes selectors_with("box-shadow:0 0 0 6px var(--bg-canvas)"), "main .btn:focus-visible"
    assert_includes compiled.gsub(/:\s+/, ":"), "forced-colors:active){.btn-check:checked+.btn{border-color:Highlight;border-width:2px}}"
    assert_includes compiled.gsub(/:\s+/, ":"), "forced-colors:active){:focus-visible{outline-color:Highlight}}"
  end

  test "LAY-57 boxes and fields keep the borders they have today" do
    assert_includes declared(".form-control"), "border:var(--bs-border-width) solid #8a6a71"
    assert_includes declared(".form-select"), "border:var(--bs-border-width) solid #8a6a71"
    assert_includes declared(".form-check-input"), "border:var(--bs-border-width) solid var(--bs-border-color)"
    card = declared(".card")
    assert_includes card, "--bs-card-border-width:var(--bs-border-width)"
    assert_includes card, "--bs-card-border-color:var(--bs-border-color-translucent)"
    assert_match(/\$input-border-color:\s*#8a6a71/, Rails.root.join("app/assets/stylesheets/_bootstrap_variables.scss").read)
  end

  test "LAY-99 the search button sits 1px inside the field so the field's border stays whole" do
    button = declared(".deck-detail-search .deck-detail-search-button")
    assert_includes button, "position:absolute"
    assert_includes button, "inset-block:1px"
    assert_includes button, "inset-inline-start:1px"
    refute_includes button, "inset-block:0"
    assert_no_match(/border(-\w+)*:\s*(0|none)/, declared(".deck-detail-search .form-control"))
  end

  test "LAY-109 no view, component or helper uses the Bootstrap text-secondary utility, which paints the neutral fill" do
    offenders = %w[app/views app/shared app/helpers].flat_map { Dir[Rails.root.join(_1, "**/*.{erb,rb}")] }.select do |path|
      File.read(path).match?(/(?<![\w-])text-secondary(?![\w-])/)
    end
    assert_empty offenders.map { Pathname(_1).relative_path_from(Rails.root).to_s }
    assert_includes declared(".deck-detail-description"), "color:var(--text-secondary)"
  end

  test "LAY-110 the field's text starts after the end of the search button, which is 1px inside the field" do
    field = declared(".deck-detail-search .form-control")[/padding-inline-start:([\d.]+)rem/, 1].to_f
    button = declared(".deck-detail-search .deck-detail-search-button")
    width = button[/inline-size:([\d.]+)rem/, 1].to_f
    assert_operator width, :>, 0, "the button has a fixed width"
    assert_operator field * 16, :>, 1 + width * 16
    assert_includes button, "inset-inline-start:1px"
  end

  test "LAY-100 the preview button takes its own room: the name wraps, the button neither overlays nor shrinks" do
    assert_includes declared(".deck-line-name"), "display:flex"
    assert_includes declared(".deck-line-name a"), "overflow-wrap:break-word"
    assert_includes declared(".deck-line-name a"), "min-inline-size:0"
    toggle = declared(".deck-line-name .deck-card-preview-toggle")
    assert_includes toggle, "flex:none"
    assert_no_match(/position:\s*(absolute|fixed)|margin[^;]*-/, toggle)
  end

  test "LAY-102 neither the deck lines nor the suggestions carry the list margin that lowers all but the first card" do
    assert_includes declared(".deck-detail-list .deck-line,.deck-suggestion"), "margin-block-start:0"
  end

  test "LAY-103 and LAY-104 the owner's line is a grid with the controls in their own last column, and the library line is a wrapping row" do
    line = declared(".deck-detail-list .deck-line--owner")
    assert_includes line, "display:grid"
    assert_match(/grid-template-columns:auto minmax\(0, ?1fr\) auto auto/, line)
    assert_includes declared(".deck-line--owner>.deck-line-controls"), "grid-column:4"
    assert_includes declared(".deck-detail-section--crypt .deck-line--owner>.deck-line-controls"), "grid-row:1/span 2"
    library = declared(".deck-detail-section--library .deck-detail-list .deck-line--owner")
    assert_includes library, "display:flex"
    assert_includes library, "flex-wrap:wrap"
    assert_includes declared(".deck-detail-section--library .deck-detail-list .deck-line--owner>.deck-line-controls"), "margin-inline-start:auto"
  end

  test "LAY-105 and LAY-112 the three quantity controls are one box of 1.5rem, 1.75rem and 1.5rem with a subtle 1px border and small corners, focus kept inside" do
    box = declared(".deck-line-stepper")
    assert_includes box, "border:1px solid var(--border-subtle)"
    assert_includes box, "border-radius:var(--radius-sm)"
    refute_includes box, "radius-pill"
    assert_includes box, "overflow:hidden"
    assert_includes declared(".deck-line-stepper .btn"), "inline-size:1.5rem"
    assert_includes declared(".deck-line-stepper .form-control"), "inline-size:1.75rem"
    assert_includes declared(".deck-line-stepper .btn:focus-visible"), "outline-offset:-2px"
    assert_includes declared(".deck-line-stepper .form-control:focus,.deck-line-stepper .form-control:focus-visible"), "outline:2px solid var(--border-focus)"
  end

  test "LAY-112 under forced-colors the stepper keeps its limit and its dividers" do
    css = compiled.gsub(/:\s+/, ":")
    assert_match(/forced-colors:active\)\{\.deck-line-stepper\{border-color:ButtonBorder\}\.deck-line-stepper \.deck-line-quantity\{border-inline-color:ButtonBorder\}\}/, css)
    assert_includes declared(".deck-line-stepper .deck-line-quantity"), "border-inline:1px solid var(--border-subtle)"
  end

  test "LAY-111 the crypt of the deck page asks for a minimum per column, and the precon and the TWDA keep the two columns" do
    assert_includes declared(".deck-detail-section--crypt .deck-detail-list"), "grid-template-columns:repeat(2, minmax(0, 1fr))"
    page = declared(".deck-page .deck-detail-section--crypt .deck-detail-list")
    assert_match(/grid-template-columns:repeat\(auto-fit, ?minmax\(min\(100%, ?26rem\), ?1fr\)\)/, page)
    assert_equal [], selectors_with("min(100%, 26rem)").reject { _1.include?(".deck-page ") }
  end

  test "LAY-113 the type badges of the owner's line sit in a box of their own width, and elsewhere the box is display: contents" do
    assert_includes declared(".deck-line-types"), "display:contents"
    box = declared(".deck-line--owner>.deck-line-types")
    assert_includes box, "display:flex"
    assert_includes box, "flex-wrap:nowrap"
    assert_includes box, "justify-self:start"
    assert_includes box, "grid-column:2/span 2"
  end

  test "LAY-121 the 72ch limit of p, li and dd does not reach the lines, notes and rules inside the deck, statistics and style boxes" do
    assert_includes declared("p,li,dd"), "max-width:72ch"
    assert_includes declared(":is(.deck-detail,.stat-box,.style-profile-panel) :is(p:not(.deck-detail-comment),li,dd)"), "max-width:none"
    assert_operator compiled.index(":is(.deck-detail,.stat-box,.style-profile-panel) :is(p:not(.deck-detail-comment),li,dd)"), :>, compiled.index("p,li,dd{max-width:72ch}")
  end

  test "LAY-122 and LAY-127 the type badges of the owner's library line stay side by side in a row of their own below the name and the controls" do
    assert_includes declared(".deck-line--owner>.deck-line-types"), "flex-wrap:nowrap"
    refute_includes declared(".deck-line--owner>.deck-line-types"), "flex-wrap:wrap"
    types = declared(".deck-detail-section--library .deck-detail-list .deck-line--owner>.deck-line-types")
    assert_includes types, "flex:0 0 100%"
    assert_includes types, "order:1"
    assert_includes declared(".deck-detail-list .deck-line--owner>.deck-line-types"), "grid-column:1/-1"
    assert_match(/grid-template-columns:auto minmax\(0, ?1fr\)/, declared(".deck-detail-list .deck-line--owner"))
  end

  test "LAY-127 the library line of the owner has no row gap, and the badges take their room only when they show" do
    assert_includes declared(".deck-detail-section--library .deck-detail-list .deck-line--owner"), "row-gap:0"
    refute_match(/row-gap:var/, declared(".deck-detail-section--library .deck-detail-list .deck-line--owner"))
    badges = declared(".deck-detail-section--library .deck-detail-list .deck-line--owner>.deck-line-types:has(.badge:not(.visually-hidden))")
    assert_includes badges, "margin-block-start:var(--space-1)"
    refute_match(/margin/, declared(".deck-detail-section--library .deck-detail-list .deck-line--owner>.deck-line-types"))
  end

  test "LAY-132 the modes of the deck page leave 16px below, as the boxes are apart" do
    assert_includes declared(".deck-page>.deck-detail-choices"), "margin-block-end:var(--space-4)"
    assert_match(/--space-4:\s*16px/, Rails.root.join("app/assets/stylesheets/tokens.css").read)
  end

  test "LAY-128 the name basis is its longest word and the controls drop only when that does not fit beside them" do
    name = declared(".deck-detail-section--library .deck-detail-list .deck-line--owner>.deck-line-name")
    assert_includes name, "flex:1 1 0"
    assert_includes name, "min-inline-size:min-content"
    assert_includes name, "max-inline-size:100%"
    assert_includes declared(".deck-line--owner .deck-line-name a"), "overflow-wrap:break-word"
    refute_includes declared(".deck-line--owner .deck-line-name a"), "anywhere"
    assert_includes declared(".deck-detail-section--library .deck-detail-list .deck-line--owner>.deck-line-controls"), "flex:none"
  end

  test "LAY-124 only the crypt line of the owner drops the name floor, and the narrow rule still wins" do
    crypt = declared(".deck-detail-section--crypt .deck-detail-list .deck-line--owner")
    assert_includes crypt, "grid-template-columns:auto minmax(0, 1fr) auto auto"
    assert_includes crypt, "grid-template-columns:auto minmax(0, 1fr)"
    assert_match(/minmax\(0, ?1fr\)/, declared(".deck-detail-list .deck-line--owner"))
    narrow = compiled.gsub(/:\s+/, ":")[/\(max-width:36rem\)\{\.deck-detail-list \.deck-line--owner,\.deck-detail-section--crypt \.deck-detail-list \.deck-line--owner\{grid-template-columns:auto minmax\(0, ?1fr\)\}/]
    assert narrow, "the narrow rule covers the crypt line"
  end

  test "LAY-125 the library groups are at most two columns of at least 19rem, and one column when the section holds no two" do
    rule = declared(".deck-detail-boxes")
    assert_includes rule, "display:grid"
    assert_match(/grid-template-columns:repeat\(auto-fit, ?minmax\(max\(min\(100%, ?19rem\), ?(?:calc)?\(\(?100% - var\(--space-3\)\)? \/ 2\)?\), ?1fr\)\)/, rule)
  end

  test "LAY-126 one selector declares the columns of the groups, and no page has a rule of its own" do
    with_columns = selectors_with("auto-fit").select { _1.include?("deck-detail-boxes") }
    assert_equal [ ".deck-detail-boxes" ], with_columns.map(&:strip)
    assert_empty blocks(".deck-page .deck-detail-boxes")
    refute_match(/\.(?:twda|precon)[\w-]* \.deck-detail-boxes/, compiled)
    assert_empty selectors_with("26rem").grep(/boxes/)
  end

  test "LAY-123 the names of the lines break between words, and anywhere is not used for them nor is break-all" do
    name = declared(".deck-line-name a")
    assert_includes name, "overflow-wrap:break-word"
    refute_includes name, "anywhere"
    assert_includes declared(".deck-line-name"), "min-inline-size:min-content"
    assert_includes declared(".deck-line-name"), "max-inline-size:100%"
    refute_match(/word-break:\s*break-all/, compiled)
  end

  test "LAY-114 the controls take a row under the name on a narrow line, and the name breaks only where it must" do
    assert_includes declared(".deck-line--owner .deck-line-name a"), "overflow-wrap:break-word"
    refute_includes declared(".deck-line--owner .deck-line-name a"), "anywhere"
    css = compiled.gsub(/:\s+/, ":")
    start = css.index("(max-width:36rem){") or flunk("the narrow rule")
    narrow = css[start, 900][/\.deck-detail-list \.deck-line--owner>\.deck-line-controls\{[^{}]*\}/]
    assert narrow, "the narrow rule of the controls"
    assert_includes narrow, "grid-column:1/-1"
    assert_includes narrow, "grid-row:auto"
  end

  test "LAY-101 the active pill takes the selected tokens and no action crimson is left in the pills" do
    pills = blocks(".nav-pills").last.gsub(/:\s+/, ":")
    assert_includes pills, "--bs-nav-pills-link-active-color:var(--accent-primary)"
    assert_includes pills, "--bs-nav-pills-link-active-bg:var(--selected-bg)"
    active = declared(".nav-pills .nav-link.active")
    assert_includes active, "background:var(--selected-bg)"
    assert_includes active, "color:var(--accent-primary)"
    assert_no_match(/action-primary|--bs-primary|#d60f35/i, pills + active)
  end

  test "LAY-115 the suggestion tabs sit in a bordered box, the active one bold without underline and marked under forced-colors" do
    box = declared(".deck-suggestions-header .nav-pills")
    assert_includes box, "border:1px solid var(--border-subtle)"
    assert_includes box, "border-radius:var(--radius-md)"
    assert_includes declared(".nav-pills .nav-link.active"), "font-weight:600"
    assert_includes declared(".nav-pills .nav-link[aria-current=page]"), "text-decoration:none"
    assert_includes compiled.gsub(/:\s+/, ":"), "forced-colors:active){.nav-pills .nav-link.active{outline:2px solid Highlight;outline-offset:-2px}}"
    # The navbar and the other tabs keep the underline of the current page.
    assert_includes declared(".nav-link[aria-current=page]"), "text-decoration:underline"
  end

  test "LAY-116 the suggested name has no underline at rest and gets it under the pointer" do
    assert_includes declared(".deck-suggestion-name a"), "text-decoration:none"
    assert_includes declared(".deck-suggestion-name a:hover"), "text-decoration:underline"
  end

  test "LAY-117 the bar is 8px with round ends and the legend items are chips without brackets, only under .stat-box" do
    bar = declared(".stat-box .deck-detail-bar")
    assert_includes bar, "block-size:.5rem"
    assert_includes bar, "border-radius:var(--radius-pill)"
    assert_includes bar, "overflow:hidden"
    chip = declared(".stat-box .deck-distribution-item")
    %w[margin:0 border:1px\ solid\ var(--border-subtle) background:var(--bg-surface-elevated)].each { assert_includes chip, _1.delete("\\") }
    assert_equal [ ".stat-box .deck-detail-share::before", ".stat-box .deck-detail-share::after" ], selectors_with("content:none").grep(/deck-detail-share/)
    assert_includes declared(".deck-detail-share::before"), 'content:"("'
    assert_equal [], selectors_with("block-size:.5rem").grep(/deck-detail-bar/).reject { _1.start_with?(".stat-box ") }
  end

  test "LAY-118 the statistics title is 22px bold, the rules sit in the header and the note, and the legal range is green" do
    title = declared(".deck-page-statistics .deck-statistics-title")
    assert_includes title, "font-size:var(--text-xl)"
    assert_includes title, "font-weight:700"
    assert_includes declared(".deck-page-statistics>.card-body"), "padding:0"
    assert_includes declared(".deck-statistics-header"), "border-block-end:1px solid var(--border-subtle)"
    note = declared(".deck-statistics-note")
    assert_includes note, "border-block-start:1px solid var(--border-subtle)"
    assert_match(/margin:var\(--space-4\) 0 0/, note)
    assert_includes note, "color:var(--text-muted)"
    assert_includes declared(".stat-box-aside .stat-box-legal"), "color:var(--success)"
    assert_includes declared(".stat-box-aside"), "color:var(--text-muted)"
  end

  test "LAY-119 the panel has its own padding, a rule under the header and over the note, the title in 2xl bold and the pills beside it" do
    assert_includes declared(".style-profile-panel"), "padding:var(--space-4)"
    assert_includes declared(".style-profile-panel>.card-body"), "padding:0"
    assert_includes declared(".style-profile-panel .style-profile-header"), "border-block-end:1px solid var(--border-subtle)"
    assert_includes declared(".style-profile-note"), "border-block-start:1px solid var(--border-subtle)"
    assert_includes declared(".style-profile-note"), "color:var(--text-muted)"
    heading = declared(".style-profile-heading")
    assert_includes heading, "display:flex"
    assert_includes heading, "justify-content:space-between"
    assert_includes declared(".page-title"), "font-size:var(--text-2xl)"
    assert_includes declared(".page-title"), "font-weight:700"
    assert_includes declared(".style-profile-pills>li"), "margin:0"
    assert_includes declared(".style-profile-pills"), "align-items:center"
  end

  test "LAY-120 the signature title is in capitals by style, the parts share a baseline and no item carries the list margin" do
    assert_includes declared(".player-signature-title"), "text-transform:uppercase"
    assert_includes declared(".player-signature-items"), "align-items:baseline"
    assert_includes declared(".player-signature-items>li"), "margin:0"
  end
end
