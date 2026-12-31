require "test_helper"

class FooterLayoutTest < ActionDispatch::IntegrationTest
  OPEN = ".rd-legal:has(>.rd-legal__details[open])"

  test "FTR-01 the version is a one-line badge styled like the credits button, still linking to the history" do
    get root_path

    assert_select "body > footer .rd-legal > a.badge.rd-legal__version[href=?]", changelog_path do |link|
      assert_equal "v#{ApplicationVersion::VERSION}, histórico de versões", link.first["aria-label"]
    end
    badge = declared(".rd-legal a.rd-legal__version")
    %w[background:var(--bg-surface-hover) color:var(--text-primary) white-space:nowrap display:inline-flex align-items:center].each do |declaration|
      assert_includes badge, declaration
    end
    assert_includes badge, "border:1px solid var(--border-subtle)"
    assert_includes declared(".rd-legal a.rd-legal__version .icon"), "color:var(--accent-primary)"
    assert_includes declared(".rd-legal a.rd-legal__version:is(:hover,:focus-visible)"), "background:var(--selected-bg)"
  end

  test "FTR-02 closed, the two-line notice has the credits button on its right, before the version" do
    get root_path

    assert_select ".rd-legal__notice strong", I18n.t("partials.legal.fan_lead")
    assert_select ".rd-legal__notice", I18n.t("partials.legal.fan_notice")
    assert_includes declared(".rd-legal"), "grid-template-columns:auto minmax(0, 1fr) auto auto"
    notice = declared(".rd-legal__notice")
    %w[grid-area:1/2 -webkit-line-clamp:2 overflow:hidden].each { assert_includes notice, _1 }
    assert_includes declared(".rd-legal__details"), "display:contents"
    assert_includes declared(".rd-legal__details>summary"), "grid-area:1/3"
    assert_includes declared(".rd-legal a.rd-legal__version"), "grid-area:1/4"
  end

  test "FTR-03 open, the panel flows in two columns below the notice and the button" do
    assert_includes declared(".rd-legal__details::details-content"), "grid-area:2/2/auto/4"
    panel = declared(".rd-legal__panel")
    [ "grid-template-columns:repeat(auto-fit, minmax(min(16rem, 100%), 1fr))", "max-block-size:50vh", "overflow-y:auto",
      "border:1px solid var(--selected-border)", "border-radius:var(--radius-lg)" ].each { assert_includes panel, _1 }
    assert_no_match(/position:|bottom:/, panel)
    assert_includes declared(".rd-legal__panel p"), "border-inline-start:2px solid var(--selected-border)"
    assert_includes declared(".rd-legal__panel p+p"), "border-inline-start-color:var(--library-mid)"
  end

  test "FTR-04 the closed footer keeps the seal height from 48rem and reserves two rows below it" do
    [ ".rd-legal__details>summary", ".rd-legal a.rd-legal__version" ].each do |control|
      %w[box-sizing:border-box min-block-size:1.5rem line-height:1].each { assert_includes declared(control), _1 }
      assert_includes declared(control), "padding:.35em .65em"
    end
    assert_includes declared(".rd-legal>a:first-child"), "grid-area:1/1"
    assert_includes compiled, "--footer-height:3.8125rem"
    assert_match(/@media\s*\(width < 48rem\)\{\s*:root\s*\{\s*--footer-height:5\.75rem/, compiled)
  end

  test "FTR-05 the credits control is a filled wine button with a chevron that turns down when open" do
    get root_path

    assert_select ".rd-legal__details > summary > svg.icon-chevron-down[aria-hidden=true]", 1
    button = declared(".rd-legal__details>summary")
    %w[background:var(--bg-surface-hover) border-radius:var(--radius-sm) list-style:none].each { assert_includes button, _1 }
    assert_includes declared(".rd-legal__details[open]>summary"), "background:var(--selected-bg)"
    assert_includes declared(".rd-legal__details[open]>summary"), "margin-block-end:0"
    assert_includes declared(".rd-legal__details>summary .icon"), "transform:rotate(-90deg)"
    assert_includes declared(".rd-legal__details[open]>summary .icon"), "transform:none"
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
