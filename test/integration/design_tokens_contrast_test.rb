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
    "warning" => "#fbbf24"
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

  # Page background and content panel: the user's values of 2026-12-14 (DSV-16).
  PAGE = {
    "page-base" => "#161914", "page-glow" => "rgba(31, 138, 126, 0.45)",
    "page-teal" => "#1b6e64", "page-teal-deep" => "#114740", "page-brown" => "#22170f", "page-brown-deep" => "#2b1b11",
    "page-gradient" => "radial-gradient(circle at 0% 0%, var(--page-glow) 0%, transparent 45%), " \
                       "linear-gradient(135deg, var(--page-teal) 0%, var(--page-teal-deep) 28%, var(--page-base) 55%, var(--page-brown) 80%, var(--page-brown-deep) 100%)",
    "panel-tint" => "linear-gradient(145deg, rgba(17, 71, 64, 0.35) 0%, rgba(0, 0, 0, 0.52) 100%)",
    "box-bg" => "rgba(0, 0, 0, 0.45)"
  }.freeze

  test "declares the page gradient, the panel and the box with the user's values (DSV-16)" do
    PAGE.each { |name, value| assert_equal value, @tokens[name], "--#{name}" }
    assert_nil @tokens["wash-alpha"]
  end

  # The opaque linear stops of --page-gradient, in order.
  def page_stops
    @tokens.fetch("page-gradient")[/linear-gradient\((.*)\)\z/, 1].scan(/var\(--([\w-]+)\)/).flatten.map { @tokens.fetch(_1) }
  end

  # Over a stop the glow covers with alpha 0 to its peak and the watermark with 0 or its alpha.
  # Each channel is linear in the position between stops and in each alpha, and so is the panel
  # composed over it; luminance is convex in each channel, so the lightest point, bare or under
  # the panel, is one of these corners. Blur (backdrop-filter) averages neighbouring points, so
  # it never exceeds that maximum.
  def page_corners
    glow, peak = rgba(@tokens.fetch("page-glow"))
    accent = @tokens.fetch("accent-primary")
    watermark = @tokens.fetch("watermark-alpha").to_f
    page_stops.product([ 0.0, peak ], [ 0.0, watermark ]).map { |stop, g, w| blend(accent, w, blend(glow, g, stop)) }
  end

  def lightest(colors) = colors.max_by { luminance(_1) }

  # The panel over a page color: the black floor, then the tint's lighter (top-left) stop.
  def panel_over(color)
    floor, floor_alpha = rgba(@tokens.fetch("panel-floor"))
    tint, tint_alpha = rgba(@tokens.fetch("panel-tint"))
    blend(tint, tint_alpha, blend(floor, floor_alpha, color))
  end

  # Worst case: [background, [primary, secondary, muted], accent].
  PANEL_MATRIX = {
    "panel over the lightest point" => [ "#0c2a27", [ 12.57, 8.24, 4.57 ], 5.15 ],
    "box over that panel" => [ "#071715", [ 15.15, 9.92, 5.5 ], 6.2 ]
  }.freeze

  test "text keeps AA on the panel and on its boxes over the lightest point of the page (DSV-04, DSV-16)" do
    assert_equal "#1d7b70", lightest(page_corners), "the glow over --page-teal"
    panel = lightest(page_corners.map { panel_over(_1) })
    box = blend(*rgba(@tokens.fetch("box-bg")), panel)
    { "panel over the lightest point" => panel, "box over that panel" => box }.each do |name, background|
      color, matrix, accent = PANEL_MATRIX.fetch(name)
      assert_equal color, background, name
      TEXTS.zip(matrix).each do |text, expected|
        value = ratio(@tokens.fetch(text), background)
        assert_operator value, :>=, 4.5, "--#{text} on the #{name}"
        assert_in_delta expected, value, TOLERANCE, "--#{text} on the #{name}"
      end
      value = ratio(@tokens.fetch("accent-primary"), background)
      assert_operator value, :>=, 3.0, "--accent-primary on the #{name}"
      assert_in_delta accent, value, TOLERANCE, "--accent-primary on the #{name}"
    end
  end

  test "the page itself, the user's box alone and a thinner floor fail AA there (DSV-16)" do
    lightest = lightest(page_corners)
    muted = @tokens.fetch("text-muted")
    { "page" => [ lightest, 1.53 ],
      "black box at 0.45 without the floor" => [ blend("#000000", 0.45, lightest), 3.28 ],
      "tint without the floor" => [ blend("#114740", 0.35, lightest), 1.95 ],
      "floor at 0.76" => [ blend("#114740", 0.35, blend("#000000", 0.76, lightest)), 4.47 ] }.each do |name, (background, expected)|
      assert_operator ratio(muted, background), :<, 4.5, name
      assert_in_delta expected, ratio(muted, background), TOLERANCE, name
    end
  end

  test "the panel paints the floor under the tint and the boxes paint --box-bg (DSV-16)" do
    strip = ->(path) { Rails.root.join("app/assets/stylesheets/#{path}").read.gsub(%r{/\*.*?\*/}m, "") }
    panel = strip.("base.css")[/body::before \{([^}]*grid-area: main[^}]*)\}/, 1]
    assert_match(/background: var\(--panel-tint\), var\(--panel-floor\);/, panel)
    assert_match(/backdrop-filter: blur\(var\(--box-blur\)\);/, panel)
    card = strip.("components.css")[/\.ui-card \{([^}]*)\}/, 1]
    assert_match(/background: var\(--box-bg\);/, card)
  end

  # The <style> of each static error page carries its own copy of the tokens (DSY-30).
  PUBLIC_PAGES = %w[400 404 406-unsupported-browser 422 500].map { Rails.root.join("public/#{_1}.html") }.freeze

  def page_tokens(path)
    tokens(path.read[%r{<style>(.*?)</style>}m, 1])
  end

  test "every mandatory pair meets its minimum in the style of each public page (DSY-05)" do
    PUBLIC_PAGES.each do |path|
      page = page_tokens(path)
      REQUIRED_PAIRS.each do |foreground, (minimum, expected)|
        BACKGROUNDS.zip(expected).each do |background, matrix|
          value = ratio(page.fetch(foreground), page.fetch(background))
          assert_operator value, :>=, minimum, "#{path.basename}: --#{foreground} on --#{background}"
          assert_in_delta matrix, value, TOLERANCE, "#{path.basename}: --#{foreground} on --#{background}"
        end
      end
      assert_operator ratio(page.fetch("text-on-accent"), page.fetch("accent-primary")), :>=, 4.5, path.basename.to_s
    end
  end

  test "each public page declares the same tokens as tokens.css (DSY-30)" do
    PUBLIC_PAGES.each do |path|
      page = page_tokens(path)
      COLORS.each_key { |name| assert_equal @tokens.fetch(name), page[name], "#{path.basename}: --#{name}" }
      assert_equal @tokens, page, path.basename.to_s
    end
  end

  test "the manifest declares the cascade order of the layers" do
    manifest = Rails.root.join("app/assets/stylesheets/application.css").read.gsub(%r{/\*.*?\*/}m, "")

    assert_match(/^@layer base, controls, components;$/, manifest)
  end
end
