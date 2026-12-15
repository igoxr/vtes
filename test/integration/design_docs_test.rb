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

  STATE = Rails.root.join(".specs/STATE.md")
  FEATURE = ".specs/features/bootstrap-design-system/"

  # Old design system docs and the distinct requirement IDs each one had when the note was added:
  # the note supersedes them, it does not delete them.
  OLD_SPECS = {
    "design-system/spec.md" => 29, "design-system/design.md" => 28, "design-system/tasks.md" => 29,
    "design-system/coverage-matrix.md" => 29, "design-system-v2/spec.md" => 16,
    "design-system-v2/design.md" => 5, "design-system-v2/tasks.md" => 18
  }.transform_keys { Rails.root.join(".specs/features", _1) }.freeze

  # Design docs in force (BSD-28): they may not name the old frameworks at all.
  ACTIVE_DOCS = [ DESIGN_MD, DESIGN_JSON, *Rails.root.glob(".impeccable/surfaces/*.md"),
                  Rails.root.join("PRODUCT.md"), Rails.root.join("README.md") ].freeze

  # The note right under the H1 (before the first ## section) that marks a doc as history.
  def validity_note(path) = path.read.split(/^## /, 2).first[/^> \*\*Nota de vigência[^\n]*/]

  # STATE.md decisions: "AD-NNN" => [heading, block text].
  def decisions
    section = STATE.read.split(/^## Decisions\n/, 2).last.split(/^## /, 2).first
    section.split(/^(?=### AD-)/).grep(/\A### AD-/).to_h { [ _1[/\A### (AD-\d{3})/, 1], [ _1.lines.first.chomp, _1 ] ] }
  end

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

  test "each old design system spec, design and task list carries the validity note and keeps its requirements (BSD-26)" do
    OLD_SPECS.each do |path, ids|
      name = path.relative_path_from(Rails.root).to_s
      note = validity_note(path)
      assert note, "#{name} has no validity note under its title"
      [ FEATURE, "Bootstrap", "AD-028", "histórico" ].each { assert_includes note, _1, name }
      assert_operator path.read.scan(/\b(?:DSY|DSV)-\d+\b/).uniq.size, :>=, ids, "#{name} lost requirements"
    end
    assert_includes Rails.root.join(".specs/features/design-system/spec.md").read, "(DSY-03)"
    assert_match(/^2\. The system SHALL oferecer partials ERB/, Rails.root.join(".specs/features/design-system-v2/spec.md").read)
  end

  test "STATE.md supersedes AD-017, AD-024 and AD-021 and records AD-028 to AD-033 (BSD-27)" do
    ads = decisions

    assert_includes ads.fetch("AD-017").first, "(superseded by AD-028)"
    assert_includes ads.fetch("AD-024").first, "(superseded by AD-028)"
    assert_includes ads.fetch("AD-021").first, "(superseded by AD-033)"
    (28..33).each { assert ads.key?("AD-0#{_1}"), "AD-0#{_1} missing" }
    %w[AD-018 AD-019 AD-020 AD-022 AD-023 AD-025 AD-026 AD-027 AD-028 AD-029 AD-030 AD-031 AD-032 AD-033].each do |id|
      assert_no_match(/superseded|superada/i, ads.fetch(id).first, "#{id} is still in force")
    end
    assert_equal 1, STATE.read.scan(/^### AD-028\b/).size
    [ "Bootstrap 5.3", "dartsass-rails", "ViewComponent", "app/shared", 'data-bs-theme="dark"' ].each do |text|
      assert_includes ads.fetch("AD-028").last, text
    end
    assert_includes ads.fetch("AD-033").last, "public/bootstrap-errors.css"
  end

  test "the old frameworks appear only in historical notes: superseded decisions and docs under a validity note (BSD-28)" do
    ACTIVE_DOCS.select(&:file?).each do |path|
      assert_no_match LegacyKitMarkup::FRAMEWORK_NAMES, text_of(path), path.relative_path_from(Rails.root).to_s
    end

    in_force = STATE.read.lines.grep(LegacyKitMarkup::FRAMEWORK_NAMES) -
      decisions.values.select { _1.first.include?("superseded by") }.flat_map { _1.last.lines }
    assert_empty in_force, "STATE.md names an old framework outside a superseded decision"

    # This feature's own spec, design, tasks and context are the changelog of the migration.
    specs = Rails.root.glob(".specs/**/*.md").reject { _1.to_s.include?(FEATURE) || _1 == STATE }
    naming = specs.select { _1.read.match?(LegacyKitMarkup::FRAMEWORK_NAMES) }
    assert_operator naming.size, :>=, 5
    naming.each { assert validity_note(_1), "#{_1.relative_path_from(Rails.root)} names an old framework without a validity note" }
  end
end
