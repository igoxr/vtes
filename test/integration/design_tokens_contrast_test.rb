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
    "library-dark" => "#0e2925", "library-mid" => "#235d56", "library-light" => "#96aba2",
    "crypt-dark" => "#3d2d22", "crypt-mid" => "#89612e", "crypt-light" => "#c4a984"
  }.freeze

  TEXTS = %w[text-primary text-secondary text-muted].freeze

  # Each gradient stop composed at --wash-alpha over --bg-canvas: [color, [primary, secondary, muted]].
  WASH_MATRIX = {
    "library-light" => [ "#232524", [ 12.71, 8.32, 4.62 ] ],
    "library-mid" => [ "#0f1616", [ 15.09, 9.88, 5.48 ] ],
    "crypt-mid" => [ "#21170f", [ 14.49, 9.49, 5.26 ] ],
    "crypt-dark" => [ "#130e0d", [ 15.78, 10.34, 5.73 ] ]
  }.freeze

  # C = alpha * color + (1 - alpha) * background, for an opaque color and an opacity.
  def blend(hex, alpha, background)
    "#" + rgb(hex).zip(rgb(background)).map { |c, bg| format("%02x", (alpha * c + (1 - alpha) * bg).round) }.join
  end

  # The --gradient-brand stops as [token name, position from 0 to 1].
  def gradient_stops
    @tokens.fetch("gradient-brand").scan(/var\(--([\w-]+)\)\s+(\d+)%/).map { |name, at| [ name, at.to_i / 100.0 ] }
  end

  # The gradient color at a position, interpolated per sRGB channel between its two stops.
  def gradient_at(position)
    (from, start), (to, finish) = gradient_stops.each_cons(2).find { |(_, a), (_, b)| position.between?(a, b) }
    blend(@tokens.fetch(to), (position - start) / (finish - start), @tokens.fetch(from))
  end

  test "declares the crypt and library tokens and the diagonal brand gradient (DSV-01)" do
    BRAND.each { |name, value| assert_equal value, @tokens[name], "--#{name}" }
    assert_equal "linear-gradient(135deg, var(--library-light) 0%, var(--library-mid) 32%, var(--crypt-mid) 68%, var(--crypt-dark) 100%)",
      @tokens["gradient-brand"]
  end

  # Channels change linearly between stops and luminance is convex in each channel,
  # so the lightest point of the wash is a stop: measuring the stops covers the whole gradient.
  test "text keeps AA over every composed stop of the page wash (DSV-04, DSV-16)" do
    alpha = @tokens.fetch("wash-alpha").to_f
    canvas = @tokens.fetch("bg-canvas")
    assert_operator alpha, :<=, 0.18
    assert_equal WASH_MATRIX.keys, gradient_stops.map(&:first)

    gradient_stops.each do |name, _|
      composed = blend(@tokens.fetch(name), alpha, canvas)
      color, matrix = WASH_MATRIX.fetch(name)
      assert_equal color, composed, "--#{name} at #{alpha}"
      TEXTS.zip(matrix).each do |text, expected|
        value = ratio(@tokens.fetch(text), composed)
        assert_operator value, :>=, 4.5, "--#{text} on --#{name} at #{alpha}"
        assert_in_delta expected, value, TOLERANCE, "--#{text} on --#{name} at #{alpha}"
      end
    end
  end

  # The watermark box is at most 50vmin in the bottom-right corner, so on a 135deg
  # gradient it only covers positions from 0.5 on (the crypt half).
  test "text keeps AA where the crimson logo watermark lies over the wash (DSV-16)" do
    alpha = @tokens.fetch("wash-alpha").to_f
    watermark = @tokens.fetch("watermark-alpha").to_f
    canvas = @tokens.fetch("bg-canvas")
    crypt_half = [ gradient_at(0.5) ] + gradient_stops.select { |_, at| at >= 0.5 }.map { @tokens.fetch(_1.first) }

    muted = crypt_half.map do |color|
      composed = blend(@tokens.fetch("accent-primary"), watermark, blend(color, alpha, canvas))
      TEXTS.each { |text| assert_operator ratio(@tokens.fetch(text), composed), :>=, 4.5, "--#{text} on #{composed}" }
      ratio(@tokens.fetch("text-muted"), composed)
    end
    assert_in_delta 4.90, muted.min, TOLERANCE
  end

  test "the wash rejects an alpha of 0.25 and the watermark over the library corner (DSV-16)" do
    canvas = @tokens.fetch("bg-canvas")
    muted = @tokens.fetch("text-muted")

    too_strong = blend(@tokens.fetch("library-light"), 0.25, canvas)
    assert_operator ratio(muted, too_strong), :<, 4.5
    assert_in_delta 3.99, ratio(muted, too_strong), TOLERANCE

    lightest = blend(@tokens.fetch("library-light"), @tokens.fetch("wash-alpha").to_f, canvas)
    marked = blend(@tokens.fetch("accent-primary"), @tokens.fetch("watermark-alpha").to_f, lightest)
    assert_operator ratio(muted, marked), :<, 4.5
    assert_in_delta 4.30, ratio(muted, marked), TOLERANCE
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
