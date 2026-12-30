require "test_helper"

class FooterLayoutTest < ActionDispatch::IntegrationTest
  OPEN = ".rd-legal:has(>.rd-legal__details[open])"

  test "FTR-01 the version is a filled, one-line badge that still links to the history" do
    get root_path

    assert_select "body > footer .rd-legal > a.badge.rd-legal__version[href=?]", changelog_path do |link|
      assert_equal "v#{ApplicationVersion::VERSION}, histórico de versões", link.first["aria-label"]
    end
    badge = declared(".rd-legal a.rd-legal__version")
    %w[background:var(--action-primary) color:var(--text-on-action) white-space:nowrap display:inline-flex align-items:center].each do |declaration|
      assert_includes badge, declaration
    end
    assert_includes declared(".rd-legal a.rd-legal__version:is(:hover,:focus-visible)"), "background:var(--action-primary-hover)"
  end

  test "FTR-02 closed, the credits sit under the one-line notice and the version spans both rows" do
    assert_includes declared(".rd-legal"), "grid-template-columns:auto minmax(0, 1fr) auto"
    notice = declared(".rd-legal__notice")
    %w[grid-area:1/2 text-overflow:ellipsis white-space:nowrap].each { assert_includes notice, _1 }
    assert_includes declared(".rd-legal__details"), "grid-area:2/2"
    assert_includes declared(".rd-legal a.rd-legal__version"), "grid-area:1/3/span 2"
  end

  test "FTR-03 open, the panel flows below the notice and the version" do
    assert_includes declared("#{OPEN} .rd-legal__details"), "grid-column:2/-1"
    assert_includes declared("#{OPEN} a.rd-legal__version"), "grid-area:1/3"
    panel = declared(".rd-legal__panel")
    %w[max-block-size:50vh overflow-y:auto].each { assert_includes panel, _1 }
    assert_no_match(/position:|bottom:/, panel)
    assert_includes declared(".rd-legal__panel p"), "max-inline-size:none"
  end

  test "FTR-04 closed, the two lines fit inside the seal height" do
    assert_includes declared(".rd-legal__details>summary"), "padding-block:0"
    assert_includes compiled, "--footer-height:3.8125rem"
  end

  private
    def compiled = @compiled ||= Rails.root.join("app/assets/builds/application.css").read.gsub(/\/\*.*?\*\//m, "").gsub(/:\s+/, ":")

    # Declarations of every compiled rule that lists exactly this selector.
    def declared(selector)
      wanted = selector.gsub(/\s*>\s*/, ">")
      blocks = compiled.scan(/([^{}]+)\{([^{}]*)\}/).select do |list, _|
        list.split(/,(?![^()]*\))/).any? { _1.strip.gsub(/\s*>\s*/, ">").gsub(/,\s+/, ",") == wanted }
      end
      blocks.map(&:last).join(";")
    end
end
