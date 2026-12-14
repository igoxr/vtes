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
