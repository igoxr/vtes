require "test_helper"

# The ERB component kit, the ui-* classes and the shadcn/Tailwind references are gone for good
# (BSD-14, BSD-15, BSD-28).
class LegacyReferencesTest < ActiveSupport::TestCase
  STYLESHEETS = Rails.root.join("app/assets/stylesheets")

  # Replacement components of the kit (design: Component Replacement Map).
  REPLACEMENTS = %w[button badge card form_field nav_tabs pagination toggle_chip toggle_group filter_group].freeze

  # Names the old kit used, built here so this file is the only one that spells them out.
  LEGACY_PATTERNS = {
    "shadcn" => /shadcn/i,
    "Tailwind" => /tailwind/i,
    "ui- class" => /(?<![\w-])ui-(?!monospace\b)[a-z]/,
    "data-slot" => /data-slot/,
    "components partial" => %r{render "components/}
  }.freeze

  # This file, and the helper that names the old markup for the tour tests (see its SPEC_DEVIATION).
  EXEMPT = [ "test/integration/legacy_references_test.rb", "test/test_helpers/legacy_kit_markup.rb" ].freeze
  TEXT = %w[.rb .erb .scss .css .js .yml].freeze

  def scanned_files
    (Rails.root.glob("app/**/*") + Rails.root.glob("test/**/*")).select do |path|
      path.file? && TEXT.include?(path.extname) &&
        !path.to_s.include?("/app/assets/builds/") && !path.to_s.include?("/test/fixtures/") &&
        !EXEMPT.include?(path.relative_path_from(Rails.root).to_s)
    end
  end

  def offenders(files, patterns = LEGACY_PATTERNS)
    files.flat_map do |path|
      text = path.read.scrub
      patterns.filter_map { |name, pattern| "#{path.relative_path_from(Rails.root)}: #{name}" if text.match?(pattern) }
    end
  end

  test "the ERB kit partials, UiHelper, the card filter helpers and the ui-* rules do not exist (BSD-15)" do
    refute Rails.root.join("app/views/components").exist?, "app/views/components is back"
    refute Rails.root.join("app/helpers/ui_helper.rb").exist?, "UiHelper is back"
    refute Object.const_defined?(:UiHelper), "UiHelper is defined"
    assert_empty %i[filter_group filter_chip] & CardsHelper.instance_methods
    refute STYLESHEETS.join("_kit_compat.scss").exist?

    sources = STYLESHEETS.glob("*.{scss,css}") + [ Rails.root.join("app/assets/builds/application.css") ]
    patterns = { "ui- rule" => /\.ui-[a-z]/, "button--primary" => /\.button--primary/ }
    rules = sources.select(&:file?).flat_map do |path|
      css = path.read
      patterns.filter_map { |name, pattern| "#{path.basename}: #{name}" if css.match?(pattern) }
    end
    assert_empty rules
  end

  test "the guard catches the legacy names it looks for (BSD-15) (BSD-28)" do
    samples = {
      "shadcn" => "# shadcn/ui", "Tailwind" => "tailwind.css", "ui- class" => 'class="ui-card"',
      "data-slot" => "data-slot=x", "components partial" => 'render "components/button"'
    }
    samples.each { |name, text| assert_match LEGACY_PATTERNS.fetch(name), text, name }
    assert_no_match LEGACY_PATTERNS.fetch("ui- class"), "font-family: ui-monospace, system-ui"
  end

  test "ui_helper_test.rb is gone and every replacement component has its own test (BSD-14)" do
    refute Rails.root.join("test/helpers/ui_helper_test.rb").exist?, "ui_helper_test.rb is back"

    REPLACEMENTS.each do |name|
      assert Rails.root.join("app/shared/components/#{name}_component.rb").file?, "missing #{name}_component.rb"
      assert Rails.root.join("test/components/#{name}_component_test.rb").file?, "missing test/components/#{name}_component_test.rb"
    end
    components = Rails.root.glob("app/shared/components/*_component.rb").map { _1.basename(".rb").to_s } - [ "application_component" ]
    components.each { assert Rails.root.join("test/components/#{_1}_test.rb").file?, "no test for #{_1}" }
  end

  test "app and test have no shadcn, Tailwind, ui- class, data-slot or components partial (BSD-28)" do
    assert_operator scanned_files.size, :>, 100
    assert_empty offenders(scanned_files)
    assert_equal EXEMPT, EXEMPT.select { Rails.root.join(_1).file? }, "the exempt files exist, no more are exempt"
  end
end
