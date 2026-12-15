require "test_helper"

# The design documents describe the Bootstrap design system the app really has (BSD-25..28).
class DesignDocsTest < ActiveSupport::TestCase
  DESIGN_MD = Rails.root.join("DESIGN.md")
  DESIGN_JSON = Rails.root.join(".impeccable/design.json")
  SURFACE = Rails.root.join(".impeccable/surfaces/app-views-layouts-application-html-erb.md")
  TOKENS = Rails.root.join("app/assets/stylesheets/tokens.css")

  # The color tokens the documents must carry with their current value.
  CORE_TOKENS = %w[
    --bg-canvas --bg-surface --bg-surface-elevated --bg-surface-hover --border-subtle --border-strong
    --border-control --accent-primary --action-primary --action-primary-hover --selected-bg --selected-border
    --text-primary --text-secondary --text-muted --text-on-action --danger --success --warning
    --library-mid --crypt-mid
  ].freeze

  # Normative claims of the replaced system: plain CSS with no framework or Sass.
  PLAIN_CSS_CLAIMS = /CSS puro|sem framework|sem Sass/i

  def tokens
    TOKENS.read.scan(/^\s*(--[a-z0-9-]+):\s*(#\h{6})\s*;/i).to_h { |name, value| [ name, value.downcase ] }
  end

  def design_frontmatter
    YAML.safe_load(DESIGN_MD.read[/\A---\n(.*?)\n---\n/m, 1])
  end

  def design_json = JSON.parse(DESIGN_JSON.read)

  # All the text of a document; for the JSON sidecar, its string values.
  def text_of(path)
    return path.read unless path.extname == ".json"

    strings = ->(node) { node.is_a?(Hash) ? node.values.flat_map(&strings) : node.is_a?(Array) ? node.flat_map(&strings) : [ node.to_s ] }
    strings.call(JSON.parse(path.read)).join("\n")
  end

  def markdown_bullets(section)
    section.lines.filter_map { _1.delete_prefix("- ").chomp if _1.start_with?("- ") }
  end

  test "DESIGN.md, design.json and the layout brief document Bootstrap, Sass and the dark theme, and no replaced framework (BSD-25)" do
    [ DESIGN_MD, DESIGN_JSON, SURFACE ].each do |path|
      text = text_of(path)
      name = path.relative_path_from(Rails.root).to_s
      assert_includes text, "Bootstrap", name
      assert_includes text, "Sass", name
      assert_includes text, 'data-bs-theme="dark"', name
      assert_no_match LegacyKitMarkup::FRAMEWORK_NAMES, text, name
      assert_no_match PLAIN_CSS_CLAIMS, text, name
    end
  end

  test "the color tokens of DESIGN.md and design.json are the current values of tokens.css (BSD-25)" do
    values = tokens
    colors = design_frontmatter.fetch("colors")
    meta = design_json.dig("extensions", "colorMeta")

    assert_equal colors.keys.sort, meta.keys.sort
    colors.each do |key, value|
      token = meta.dig(key, "token")
      assert values.key?(token), "#{key}: #{token.inspect} is not a color token of tokens.css"
      assert_equal values[token], value.downcase, "DESIGN.md #{key} (#{token})"
      assert_equal values[token], meta.dig(key, "canonical").downcase, "design.json #{key} (#{token})"
    end
    assert_empty CORE_TOKENS - meta.values.map { _1["token"] }, "core tokens missing from the documents"
  end

  test "the layout brief only names colors of tokens.css and carries the core ones (BSD-25)" do
    values = tokens
    hexes = SURFACE.read.scan(/#\h{6}\b/).map(&:downcase).uniq

    assert_empty hexes - values.values, "colors that are not tokens"
    %w[--bg-canvas --bg-surface --accent-primary --action-primary --text-primary --border-control].each do |token|
      assert_includes hexes, values.fetch(token), token
    end
  end

  test "DESIGN.md documents app/shared, every shared component and the mail and error page surfaces (BSD-25)" do
    text = DESIGN_MD.read
    components = Rails.root.glob("app/shared/components/*_component.rb").map { _1.basename(".rb").to_s.camelize } - [ "ApplicationComponent" ]

    assert_operator components.size, :>=, 9
    components.each { assert_includes text, "`#{_1}`" }
    %w[app/shared/components app/shared/partials _bootstrap_variables.scss _bootstrap_theme.scss mailer.scss
       public/bootstrap-errors.css].each { assert_includes text, _1 }
    Rails.root.glob("app/shared/partials/_*.html.erb").each { assert_includes text, _1.basename(".html.erb").to_s }
  end

  test "the design.json narrative is the one of DESIGN.md (BSD-25)" do
    text = DESIGN_MD.read
    narrative = design_json.fetch("narrative")
    dos, donts = text.split("## Do's and Don'ts", 2).last.split("### Don't:", 2)

    assert_equal text[/Creative North Star: "([^"]+)"/, 1], narrative["northStar"]
    assert_equal markdown_bullets(dos), narrative["dos"]
    assert_equal markdown_bullets(donts), narrative["donts"]
    narrative["rules"].each { assert_includes text, "**#{_1["name"]}.** #{_1["body"]}" }
  end
end
