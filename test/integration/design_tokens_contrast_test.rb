require "test_helper"

# Design system tokens (DSY-01, DSY-02, DSY-04) and WCAG 2.2 AA contrast of
# the mandatory pairs (DSY-05), computed by the spec's Contrast Matrix method.
class DesignTokensContrastTest < ActiveSupport::TestCase
  TOKENS_PATH = Rails.root.join("app/assets/stylesheets/tokens.css")

  # Document section 2 names plus the AA additions, with the Contrast Matrix values.
  COLORS = {
    "bg-canvas" => "#0d0d0e",
    "bg-surface" => "#141416",
    "bg-surface-elevated" => "#1c1c1f",
    "bg-surface-hover" => "#242428",
    "border-subtle" => "#26262a",
    "border-strong" => "#38383e",
    "border-focus" => "#ff5a1f",
    "border-control" => "#6d6d71",
    "accent-primary" => "#ff5a1f",
    "accent-primary-hover" => "#ff6e38",
    "accent-subtle" => "rgba(255, 90, 31, 0.14)",
    "text-primary" => "#f4f4f6",
    "text-secondary" => "#a1a1aa",
    "text-muted" => "#8a8a93",
    "text-on-accent" => "#0d0d0e",
    "danger" => "#f87171",
    "success" => "#4ade80",
    "warning" => "#fbbf24"
  }.freeze

  BACKGROUNDS = %w[bg-canvas bg-surface bg-surface-elevated bg-surface-hover].freeze

  # "Pares obrigatórios": foreground => [minimum, expected ratio per background].
  REQUIRED_PAIRS = {
    "text-primary" => [ 4.5, [ 17.68, 16.75, 15.48, 14.08 ] ],
    "text-secondary" => [ 4.5, [ 7.58, 7.18, 6.63, 6.03 ] ],
    "text-muted" => [ 4.5, [ 5.68, 5.38, 4.97, 4.52 ] ],
    "danger" => [ 4.5, [ 7.02, 6.65, 6.15, 5.59 ] ],
    "success" => [ 4.5, [ 11.15, 10.56, 9.76, 8.87 ] ],
    "warning" => [ 4.5, [ 11.64, 11.02, 10.18, 9.26 ] ],
    "border-control" => [ 3.0, [ 3.77, 3.57, 3.30, 3.00 ] ],
    "accent-primary" => [ 3.0, [ 6.23, 5.90, 5.45, 4.96 ] ]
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

    { "accent-primary" => 6.23, "accent-primary-hover" => 6.97 }.each do |background, matrix|
      value = ratio(@tokens.fetch("text-on-accent"), @tokens.fetch(background))
      assert_operator value, :>=, 4.5, "--text-on-accent on --#{background}"
      assert_in_delta matrix, value, TOLERANCE, "--text-on-accent on --#{background}"
    end
  end

  test "the method rejects the document values that the tokens replace" do
    BACKGROUNDS.zip([ 4.02, 3.81, 3.52, 3.20 ]).each do |background, matrix|
      value = ratio("#71717a", @tokens.fetch(background))
      assert_operator value, :<, 4.5, "#71717a on --#{background}"
      assert_in_delta matrix, value, TOLERANCE, "#71717a on --#{background}"
    end

    value = ratio("#ffffff", @tokens.fetch("accent-primary"))
    assert_operator value, :<, 4.5
    assert_in_delta 3.12, value, TOLERANCE
  end

  test "composes --accent-subtle over the elevated surface before measuring it" do
    elevated = @tokens.fetch("bg-surface-elevated")
    composed = composite(@tokens.fetch("accent-subtle"), elevated)

    assert_equal "#3c251f", composed
    assert_in_delta 1.20, ratio(composed, elevated), TOLERANCE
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
