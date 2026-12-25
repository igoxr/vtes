require "test_helper"

# Design system tokens (DSY-01, DSY-02, DSY-04) and WCAG 2.2 AA contrast of
# the mandatory pairs (DSY-05), computed by the spec's Contrast Matrix method.
class DesignTokensContrastTest < ActiveSupport::TestCase
  TOKENS_PATH = Rails.root.join("app/assets/stylesheets/tokens.css")

  # Document section 2 names plus the AA additions, with the Contrast Matrix values.
  COLORS = {
    "bg-canvas" => "#0a0708",
    "bg-surface" => "#150a0d",
    "bg-surface-elevated" => "#1e1012",
    "bg-surface-hover" => "#2a1418",
    "border-subtle" => "#38080f",
    "border-strong" => "#5b0714",
    "border-focus" => "#ff5e6f",
    "border-control" => "#8a6a71",
    "accent-primary" => "#ff5e6f",
    "accent-primary-hover" => "#ff7a88",
    "accent-subtle" => "rgba(255, 94, 111, 0.14)",
    "text-primary" => "#f3e8d4",
    "text-secondary" => "#cdbca5",
    "text-muted" => "#9a8a79",
    "text-on-accent" => "#0a0708",
    "text-on-action" => "#ffffff",
    "selected-bg" => "#3a0b12",
    "selected-border" => "#8d051a",
    "action-primary" => "#d60f35",
    "action-primary-hover" => "#c40025",
    "danger" => "#ff9a7a",
    "success" => "#4ade80",
    "warning" => "#fbbf24",
    "danger-fill" => "#7a1a14",
    "danger-fill-hover" => "#8f2018"
  }.freeze

  BACKGROUNDS = %w[bg-canvas bg-surface bg-surface-elevated bg-surface-hover].freeze

  # "Pares obrigatórios": foreground => [minimum, expected ratio per background].
  REQUIRED_PAIRS = {
    "text-primary" => [ 4.5, [ 16.53, 16.01, 15.21, 14.28 ] ],
    "text-secondary" => [ 4.5, [ 10.83, 10.48, 9.96, 9.35 ] ],
    "text-muted" => [ 4.5, [ 6.0, 5.81, 5.52, 5.19 ] ],
    "danger" => [ 4.5, [ 9.7, 9.39, 8.92, 8.38 ] ],
    "success" => [ 4.5, [ 11.51, 11.15, 10.59, 9.95 ] ],
    "warning" => [ 4.5, [ 12.02, 11.64, 11.05, 10.38 ] ],
    "border-control" => [ 3.0, [ 4.18, 4.05, 3.85, 3.62 ] ],
    "accent-primary" => [ 3.0, [ 6.77, 6.55, 6.22, 5.85 ] ]
  }.freeze

  TOLERANCE = 0.01

  def tokens(css)
    root = css[/:root\s*\{(.*?)\}/m, 1]
    root.scan(/--([\w-]+)\s*:\s*([^;]+);/).to_h { |name, value| [ name, value.strip ] }
  end

  def rgb(hex)
    hex.delete_prefix("#").scan(/../).map { |pair| pair.to_i(16) }
  end

  def luminance(hex)
    r, g, b = rgb(hex).map do |channel|
      c = channel / 255.0
      c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055)**2.4
    end
    0.2126 * r + 0.7152 * g + 0.0722 * b
  end

  def ratio(a, b)
    high, low = [ luminance(a), luminance(b) ].sort.reverse
    (high + 0.05) / (low + 0.05)
  end

  # C = alpha * color + (1 - alpha) * background, rounded to 8-bit integers.
  def composite(rgba, background)
    *color, alpha = rgba[/rgba\(([^)]+)\)/, 1].split(",").map(&:to_f)
    "#" + color.zip(rgb(background)).map { |c, bg| format("%02x", (alpha * c + (1 - alpha) * bg).round) }.join
  end

  setup { @tokens = tokens(TOKENS_PATH.read) }

  test "declares every color token with the Contrast Matrix value (DSY-01)" do
    COLORS.each do |name, value|
      assert_equal value, @tokens[name], "--#{name}"
    end
  end

  test "declares the spacing, radius, duration and font stack scales (DSY-02)" do
    expected = {
      "space-1" => "4px", "space-2" => "8px", "space-3" => "12px",
      "space-4" => "16px", "space-6" => "24px", "space-8" => "32px",
      "radius-xs" => "6px", "radius-sm" => "8px", "radius-md" => "10px",
      "radius-lg" => "12px", "radius-xl" => "16px", "radius-pill" => "9999px",
      "duration-fast" => "150ms",
      "font-sans" => 'system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif',
      "font-mono" => "ui-monospace, SFMono-Regular, Menlo, Consolas, monospace"
    }
    expected.each { |name, value| assert_equal value, @tokens[name], "--#{name}" }
  end

  test "declares font sizes in rem with a 0.875rem body and a 0.6875rem floor (DSY-04)" do
    sizes = @tokens.slice("text-xs", "text-sm", "text-base", "text-md", "text-lg", "text-xl")
    assert_equal 6, sizes.size
    sizes.each do |name, value|
      assert_match(/\A\d*\.?\d+rem\z/, value, "--#{name}")
      assert_operator value.to_f, :>=, 0.6875, "--#{name}"
    end
    assert_equal "0.875rem", @tokens["text-base"]
    assert_equal "0.6875rem", @tokens["text-xs"]
  end

  test "every mandatory pair meets its minimum and matches the Contrast Matrix (DSY-05)" do
    REQUIRED_PAIRS.each do |foreground, (minimum, expected)|
      BACKGROUNDS.zip(expected).each do |background, matrix|
        value = ratio(@tokens.fetch(foreground), @tokens.fetch(background))
        assert_operator value, :>=, minimum, "--#{foreground} on --#{background}"
        assert_in_delta matrix, value, TOLERANCE, "--#{foreground} on --#{background}"
      end
    end

    { "accent-primary" => 6.77, "accent-primary-hover" => 8.02 }.each do |background, matrix|
      value = ratio(@tokens.fetch("text-on-accent"), @tokens.fetch(background))
      assert_operator value, :>=, 4.5, "--text-on-accent on --#{background}"
      assert_in_delta matrix, value, TOLERANCE, "--text-on-accent on --#{background}"
    end
  end

  test "the accent text meets AA on the selected chip fill" do
    value = ratio(@tokens.fetch("accent-primary"), @tokens.fetch("selected-bg"))
    assert_operator value, :>=, 4.5
    assert_in_delta 5.73, value, TOLERANCE
  end

  test "the primary button text meets AA on both action fills" do
    { "action-primary" => 5.28, "action-primary-hover" => 6.22 }.each do |background, matrix|
      value = ratio(@tokens.fetch("text-on-action"), @tokens.fetch(background))
      assert_operator value, :>=, 4.5, "--text-on-action on --#{background}"
      assert_in_delta matrix, value, TOLERANCE, "--text-on-action on --#{background}"
    end
  end

  test "the method rejects the document values that the tokens replace" do
    BACKGROUNDS.zip([ 4.15, 4.02, 3.82, 3.59 ]).each do |background, matrix|
      value = ratio("#71717a", @tokens.fetch(background))
      assert_operator value, :<, 4.5, "#71717a on --#{background}"
      assert_in_delta matrix, value, TOLERANCE, "#71717a on --#{background}"
    end

    value = ratio("#ffffff", @tokens.fetch("accent-primary"))
    assert_operator value, :<, 4.5
    assert_in_delta 2.97, value, TOLERANCE
  end

  test "composes --accent-subtle over the elevated surface before measuring it" do
    elevated = @tokens.fetch("bg-surface-elevated")
    composed = composite(@tokens.fetch("accent-subtle"), elevated)

    assert_equal "#3e1b1f", composed
    assert_in_delta 1.21, ratio(composed, elevated), TOLERANCE
  end

  # Crypt and library tokens, measured from the card backs (DSV-01).
  BRAND = {
    "library-dark" => "#162e22", "library-mid" => "#4f9f7c", "library-light" => "#5fb889",
    "crypt-dark" => "#3d2d22", "crypt-mid" => "#89612e", "crypt-light" => "#c4a984"
  }.freeze

  TEXTS = %w[text-primary text-secondary text-muted].freeze

  # C = alpha * color + (1 - alpha) * background, for an opaque color and an opacity.
  def blend(hex, alpha, background)
    "#" + rgb(hex).zip(rgb(background)).map { |c, bg| format("%02x", (alpha * c + (1 - alpha) * bg).round) }.join
  end

  # [color, alpha] of an rgba() value.
  def rgba(value)
    *color, alpha = value[/rgba\(([^)]+)\)/, 1].split(",").map(&:strip)
    [ "#" + color.map { format("%02x", _1.to_i) }.join, alpha.to_f ]
  end

  test "declares the crypt and library tokens and the diagonal brand gradient (DSV-01)" do
    BRAND.each { |name, value| assert_equal value, @tokens[name], "--#{name}" }
    assert_equal "linear-gradient(135deg, var(--library-light) 0%, var(--library-mid) 32%, var(--crypt-mid) 68%, var(--crypt-dark) 100%)",
      @tokens["gradient-brand"]
  end

  # Page background, on-wash inks and filter glass: the user's values of 2026-12-14 (DSV-16).
  PAGE = {
    "page-base" => "#161914", "page-glow" => "rgba(31, 138, 126, 0.45)",
    "page-teal" => "#1b6e64", "page-teal-deep" => "#114740", "page-brown" => "#22170f", "page-brown-deep" => "#2b1b11",
    "page-gradient" => "radial-gradient(circle at 0% 0%, var(--page-glow) 0%, transparent 45%), " \
                       "linear-gradient(135deg, var(--page-teal) 0%, var(--page-teal-deep) 28%, var(--page-base) 55%, var(--page-brown) 80%, var(--page-brown-deep) 100%)",
    "text-on-wash" => "#ffffff", "text-on-wash-secondary" => "#fbf4e8",
    "panel-floor" => "rgba(0, 0, 0, 0.78)",
    "panel-tint" => "linear-gradient(145deg, rgba(17, 71, 64, 0.35) 0%, rgba(0, 0, 0, 0.52) 100%)"
  }.freeze

  test "declares the page gradient, the on-wash inks and the filter glass with the user's values (DSV-16)" do
    PAGE.each { |name, value| assert_equal value, @tokens[name], "--#{name}" }
    assert_nil @tokens["wash-alpha"]
  end

  # The opaque linear stops of --page-gradient, in order.
  def page_stops
    @tokens.fetch("page-gradient")[/linear-gradient\((.*)\)\z/, 1].scan(/var\(--([\w-]+)\)/).flatten.map { @tokens.fetch(_1) }
  end

  # Over a stop the glow covers with alpha 0 to its peak and the watermark with 0 or its alpha.
  # Each channel is linear in the position between stops and in each alpha, and so is a box
  # composed over it; luminance is convex in each channel, so the lightest point, bare or under
  # a box, is one of these corners. Blur (backdrop-filter) averages neighbouring points, so it
  # never exceeds that maximum. The corner is lighter than any point main can show (it starts
  # below the bar), so this bounds every viewport.
  def page_corners
    glow, peak = rgba(@tokens.fetch("page-glow"))
    accent = @tokens.fetch("accent-primary")
    watermark = @tokens.fetch("watermark-alpha").to_f
    page_stops.product([ 0.0, peak ], [ 0.0, watermark ]).map { |stop, g, w| blend(accent, w, blend(glow, g, stop)) }
  end

  def lightest(colors) = colors.max_by { luminance(_1) }

  # A filter box over a page color: the black floor, then the tint's lighter (top-left) stop.
  def filter_box_over(color)
    floor, floor_alpha = rgba(@tokens.fetch("panel-floor"))
    tint, tint_alpha = rgba(@tokens.fetch("panel-tint"))
    blend(tint, tint_alpha, blend(floor, floor_alpha, color))
  end

  test "text on the page gradient uses the on-wash inks, at AA over its lightest point (DSV-04, DSV-16)" do
    page = lightest(page_corners)
    assert_equal "#1d7b70", page, "the glow over --page-teal"

    { "text-on-wash" => 5.1, "text-on-wash-secondary" => 4.66 }.each do |ink, expected|
      value = ratio(@tokens.fetch(ink), page)
      assert_operator value, :>=, 4.5, "--#{ink}"
      assert_in_delta expected, value, TOLERANCE, "--#{ink}"
    end
  end

  test "the surface inks and the crimson fail on the gradient, so they never sit on it bare (DSV-16)" do
    page = lightest(page_corners)
    { "text-primary" => 4.2, "text-secondary" => 2.75, "text-muted" => 1.53 }.each do |ink, expected|
      assert_operator ratio(@tokens.fetch(ink), page), :<, 4.5, "--#{ink}"
      assert_in_delta expected, ratio(@tokens.fetch(ink), page), TOLERANCE, "--#{ink}"
    end
    assert_operator ratio(@tokens.fetch("accent-primary"), page), :<, 3.0
    assert_in_delta 1.72, ratio(@tokens.fetch("accent-primary"), page), TOLERANCE
    # Hence the canvas halo around the focus outline in main (_components.scss).
    assert_operator ratio(@tokens.fetch("accent-primary"), @tokens.fetch("bg-canvas")), :>=, 3.0
  end

  test "text keeps AA inside a filter box over the lightest point of the page (DSV-04, DSV-16)" do
    box = lightest(page_corners.map { filter_box_over(_1) })
    assert_equal "#0c2a27", box
    TEXTS.zip([ 12.57, 8.24, 4.57 ]).each do |text, expected|
      value = ratio(@tokens.fetch(text), box)
      assert_operator value, :>=, 4.5, "--#{text} in a filter box"
      assert_in_delta expected, value, TOLERANCE, "--#{text} in a filter box"
    end
    assert_operator ratio(@tokens.fetch("accent-primary"), box), :>=, 3.0
    assert_in_delta 5.15, ratio(@tokens.fetch("accent-primary"), box), TOLERANCE
  end

  test "the user's box alone, the tint without the floor and a thinner floor fail AA there (DSV-16)" do
    page = lightest(page_corners)
    muted = @tokens.fetch("text-muted")
    { "black box at 0.45 without the floor" => [ blend("#000000", 0.45, page), 3.28 ],
      "tint without the floor" => [ blend("#114740", 0.35, page), 1.95 ],
      "floor at 0.76" => [ blend("#114740", 0.35, blend("#000000", 0.76, page)), 4.47 ] }.each do |name, (background, expected)|
      assert_operator ratio(muted, background), :<, 4.5, name
      assert_in_delta expected, ratio(muted, background), TOLERANCE, name
    end
  end

  test "main takes the on-wash inks, boxes restore the surface inks and filter boxes paint the floor (DSV-16)" do
    strip = ->(path) { Rails.root.join("app/assets/stylesheets/#{path}").read.gsub(%r{/\*.*?\*/}m, "") }
    base = strip.("_base.scss")
    main = base[/^  main \{([^}]*)\}/, 1]
    assert_match(/--text-primary: var\(--text-on-wash\);/, main)
    assert_match(/--text-secondary: var\(--text-on-wash-secondary\);/, main)
    assert_match(/--text-muted: var\(--text-on-wash-secondary\);/, main)
    assert_match(/--surface-text-muted: var\(--text-muted\);/, base[/:root \{([^}]*--surface-text[^}]*)\}/, 1])
    assert_match(/main :is\(\.card, \.landing-search, \.alert\) \{\s*--text-primary: var\(--surface-text-primary\);/, base)

    components = strip.("_components.scss")
    filter = components[/\.card:is\(\.filter-group, \.filter-box\) \{([^}]*)\}/, 1]
    assert_match(/background: var\(--panel-tint\), var\(--panel-floor\);/, filter)
    assert_match(/main :focus-visible[^{]*\{\s*box-shadow: 0 0 0 6px var\(--bg-canvas\);/, components)
  end

  # Side of the game (user decision of 2026-12-14): [data-kind] maps --kind-* to the side's tokens.
  def kind_tokens(kind)
    block = TOKENS_PATH.read[/\[data-kind="#{kind}"\]\s*\{(.*?)\}/m, 1]
    block.scan(/--([\w-]+)\s*:\s*var\(--([\w-]+)\);/).to_h { |name, source| [ name, @tokens.fetch(source) ] }
  end

  # Per side: [kind-light on kind-dark, kind-light in a filter box, kind-light on --bg-surface].
  KIND_MATRIX = { "library" => [ 6.01, 6.33, 8.05 ], "crypt" => [ 5.86, 6.8, 8.65 ] }.freeze

  test "each side's highlights keep AA on their fills, in a filter box and on the legend chip (DSV-01, DSV-16)" do
    box = lightest(page_corners.map { filter_box_over(_1) })
    KIND_MATRIX.each do |kind, (on_dark, in_box, on_surface)|
      side = kind_tokens(kind)
      assert_equal @tokens.fetch("#{kind}-dark"), side.fetch("kind-dark"), kind
      assert_equal @tokens.fetch("#{kind}-light"), side.fetch("kind-light"), kind
      { side["kind-dark"] => on_dark, box => in_box, @tokens.fetch("bg-surface") => on_surface }.each do |background, expected|
        value = ratio(side["kind-light"], background)
        assert_operator value, :>=, 4.5, "--kind-light (#{kind}) on #{background}"
        assert_in_delta expected, value, TOLERANCE, "--kind-light (#{kind}) on #{background}"
      end
      # Text on the themed header and hovered row: on-wash and surface inks, primary and secondary.
      %w[text-on-wash text-on-wash-secondary text-primary text-secondary].each do |ink|
        assert_operator ratio(@tokens.fetch(ink), side["kind-dark"]), :>=, 4.5, "--#{ink} on --kind-dark (#{kind})"
      end
    end
  end

  test "the mid tones and the muted ink fail on the dark fills, so the theme uses neither there (DSV-16)" do
    { %w[crypt-mid crypt-dark] => 2.39, %w[text-muted crypt-dark] => 3.94, %w[text-muted library-dark] => 4.34 }.each do |(ink, fill), expected|
      assert_operator ratio(@tokens.fetch(ink), @tokens.fetch(fill)), :<, 4.5, "--#{ink} on --#{fill}"
      assert_in_delta expected, ratio(@tokens.fetch(ink), @tokens.fetch(fill)), TOLERANCE, "--#{ink} on --#{fill}"
    end
    assert_operator ratio(@tokens.fetch("library-light"), lightest(page_corners)), :<, 3.0, "kind colors never on the bare gradient"
  end

  # Without @layer the cascade is the import order (AD-029): the gem's Bootstrap stack with the
  # app variables after the functions and the side colors before the maps, then the app.
  test "application.scss imports variables, bootstrap, theme, tokens and partials in that order (BSD-16)" do
    stylesheets = Rails.root.join("app/assets/stylesheets")
    imports = stylesheets.join("application.scss").read.scan(/^@import "([^"]+)";$/).flatten
    stack = Pathname(Gem.loaded_specs.fetch("bootstrap").full_gem_path).join("assets/stylesheets/_bootstrap.scss")
                                                                     .read.scan(/^@import "(bootstrap\/[^"]+)";$/).flatten - [ "bootstrap/mixins/banner" ]
    stack.insert(stack.index("bootstrap/functions") + 1, "bootstrap_variables")
    stack.insert(stack.index("bootstrap/maps"), "bootstrap_theme_colors")

    assert_equal stack + %w[bootstrap_theme tokens base controls components icons], imports
    %w[application.scss _base.scss _controls.scss _components.scss _icons.scss tokens.css].each do |name|
      assert_no_match(/^\s*@layer\b/, stylesheets.join(name).read.gsub(%r{/\*.*?\*/}m, ""), name)
    end
    refute stylesheets.join("application.css").exist?, "the old @layer manifest would shadow the build"
    refute stylesheets.join("_kit_compat.scss").exist?, "the transitional compat partial left with the kit"
  end

  # New pairs of the Bootstrap theme, over the same surfaces and the lightest point of the page.
  test "outline and chip text, on-wash links, bar links and the side fills keep AA (BSD-23)" do
    BACKGROUNDS.each do |background|
      assert_operator ratio(@tokens.fetch("text-secondary"), @tokens.fetch(background)), :>=, 4.5, "outline/chip text on --#{background}"
    end
    assert_operator ratio(@tokens.fetch("text-secondary"), @tokens.fetch("bg-surface")), :>=, 4.5, "bar and sidebar links"

    literals = Rails.root.join("app/assets/stylesheets/_bootstrap_variables.scss").read.scan(/^\$([\w-]+):\s*(#\h{6});/).to_h
    on_wash = ratio(literals.fetch("text-on-wash"), lightest(page_corners))
    assert_operator on_wash, :>=, 4.5, "links and .btn-link in main"
    assert_in_delta 5.1, on_wash, TOLERANCE

    compiled = Rails.root.join("app/assets/builds/application.css").read
    { "library" => 6.29, "crypt" => 5.51 }.each do |side, expected|
      text = compiled[/\.text-bg-#{side}\{color:(#\h{3,6})/, 1]
      text = "#" + text.delete_prefix("#").chars.map { _1 * 2 }.join if text&.size == 4
      value = ratio(text, literals.fetch("#{side}-mid"))
      assert_operator value, :>=, 4.5, ".text-bg-#{side}"
      assert_in_delta expected, value, TOLERANCE, ".text-bg-#{side}"
    end
  end

  # The e-mail is a light surface (BSD-47); text and link are measured from the compiled literals.
  test "e-mail text and link keep AA on the e-mail ground and the link is underlined (BSD-35) (BSD-47)" do
    compiled = Rails.root.join("app/assets/builds/mailer.css").read
    declaration = ->(css_class, property) { compiled[/\.email-#{css_class}\{(?:[^}]*;)?#{property}:(#\h{3,6})/, 1] }
    full = ->(hex) { hex.size == 4 ? "#" + hex.delete_prefix("#").chars.map { _1 * 2 }.join : hex }

    ground = full.(declaration.("body", "background-color"))
    assert_equal "#ffffff", ground
    text = full.(declaration.("body", "color"))
    link = full.(declaration.("link", "color"))
    assert_operator ratio(text, ground), :>=, 4.5, "e-mail text on the ground"
    assert_operator ratio(link, ground), :>=, 4.5, "e-mail link on the ground"
    assert_in_delta 5.3, ratio(link, ground), 0.1
    assert_equal ground, full.(declaration.("content", "background-color")), "the content cell sits on the same ground"
    assert_match(/\.email-link\{[^}]*text-decoration:underline/, compiled)
  end

  test "LAY-23 each library type colour keeps 3:1 on both surfaces the bar and icons sit on" do
    %w[master action political modifier combat reaction equipment retainer ally].each do |type|
      %w[bg-surface bg-surface-elevated].each do |surface|
        assert_operator ratio(@tokens["type-#{type}"], @tokens[surface]), :>=, 3.0, "--type-#{type} on --#{surface}"
      end
    end
  end

  test "LAY-24 the gold result badge and the grey strategy badge keep AA" do
    gold = blend(@tokens["warning"], 0.14, @tokens["bg-surface"])
    assert_operator ratio(@tokens["warning"], gold), :>=, 4.5
    assert_operator ratio(@tokens["text-secondary"], @tokens["bg-surface-elevated"]), :>=, 4.5
  end

  test "LAY-49 the neutral button text keeps AA at rest and on hover, and the two fills differ" do
    rest, hover = @tokens.fetch("bg-surface-hover"), @tokens.fetch("border-subtle")
    refute_equal rest, hover
    %w[text-primary text-on-wash].each do |ink|
      ink_value = @tokens[ink] || "#ffffff"
      assert_operator ratio(ink_value, rest), :>=, 4.5, "#{ink} on rest"
      assert_operator ratio(ink_value, hover), :>=, 4.5, "#{ink} on hover"
    end
    theme = Rails.root.join("app/assets/stylesheets/_bootstrap_theme.scss").read
    assert_match(/\.btn-secondary \{[^}]*--bs-btn-bg: var\(--bg-surface-hover\);[^}]*--bs-btn-hover-bg: var\(--border-subtle\)/m, theme)
  end

  test "LAY-51 the danger fill differs from the neutral and the action fills and keeps AA with white" do
    fill, hover = @tokens.fetch("danger-fill"), @tokens.fetch("danger-fill-hover")
    [ fill, hover ].each do |bg|
      assert_operator ratio(@tokens.fetch("text-on-action"), bg), :>=, 4.5, bg
      refute_includes [ @tokens.fetch("bg-surface-hover"), @tokens.fetch("action-primary"), @tokens.fetch("action-primary-hover") ], bg
    end
    refute_equal fill, hover
  end

  test "LAY-56 the totals badge text keeps AA on the selected fill and the selected chip text too" do
    assert_operator ratio(@tokens.fetch("accent-primary"), @tokens.fetch("selected-bg")), :>=, 4.5
    assert_in_delta 5.73, ratio(@tokens.fetch("accent-primary"), @tokens.fetch("selected-bg")), TOLERANCE
  end

  test "LAY-109 the description and scope texts keep AA in the page ink and in the surface ink" do
    page = lightest(page_corners)
    assert_operator ratio(@tokens.fetch("text-on-wash-secondary"), page), :>=, 4.5, "on the page gradient"
    %w[bg-canvas bg-surface bg-surface-elevated].each do |background|
      assert_operator ratio(@tokens.fetch("text-secondary"), @tokens.fetch(background)), :>=, 4.5, "on --#{background}"
    end
  end

  test "LAY-118 the legal range in --success keeps AA on the box surfaces and the note in --text-muted too" do
    %w[bg-surface bg-surface-elevated].each do |background|
      assert_operator ratio(@tokens.fetch("success"), @tokens.fetch(background)), :>=, 4.5, "success on --#{background}"
      assert_operator ratio(@tokens.fetch("text-muted"), @tokens.fetch(background)), :>=, 4.5, "note on --#{background}"
    end
  end
end
