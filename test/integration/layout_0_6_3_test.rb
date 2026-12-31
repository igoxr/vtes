require "test_helper"

class Layout063Test < ActionDispatch::IntegrationTest
  FRAME = "@media screen and (height >= 30rem)"

  test "LY3-01 with JS and enough height only main scrolls, detail pages included" do
    %w[block-size:100dvh min-block-size:0].each { assert_includes declared("html[data-js] body"), _1 }
    assert_includes declared("html[data-js] body"), "grid-template-rows:auto auto auto minmax(0, 1fr) auto"
    assert_includes declared("html[data-js] body"), "grid-template-rows:auto auto minmax(0, 1fr) auto"
    %w[overflow:auto min-block-size:0 position:relative].each { assert_includes declared("html[data-js] body>main"), _1 }

    get root_path
    assert_select "body > main#conteudo", 1
    assert_select "body > footer"
    assert_select "main footer", 0
  end

  test "LY3-02 from 48rem the sidebar fills the content row and keeps its own scroll" do
    %w[align-self:stretch block-size:auto min-block-size:0 flex-direction:column].each do
      assert_includes declared("html[data-js] body>aside"), _1
    end
    assert_includes declared("body>aside"), "overflow-y:auto"
    assert_includes declared("html[data-js] body .sidebar .offcanvas-body>nav"), "min-block-size:0"
  end

  test "LY3-03 short windows, print and no-JS keep the page scroll" do
    outside = compiled.sub(frame, "")

    assert_no_match(/100dvh/, outside)
    assert_no_match(/html\[data-js\] body\s*>\s*main/, outside)
    assert_includes declared("body"), "min-block-size:100vh"
  end

  test "LY3-04 open credits shrink the content and cap the panel on short windows" do
    assert_includes declared("html[data-js] .rd-legal__panel"), "max-block-size:min(50vh,100vh - 22rem)"
  end

  test "LY3-05 the content position is kept per history entry" do
    get root_path
    assert_select "main#conteudo[data-controller=scroll][data-action='scroll->scroll#save']"

    script = Rails.root.join("app/javascript/controllers/scroll_controller.js").read
    assert_includes script, "history.state?.turbo?.restorationIdentifier"
    assert_includes script, 'restoring = event.detail.action === "restore"'
    assert_includes script, "if (restoring && positions.has(this.key)) this.element.scrollTop = positions.get(this.key)"
    assert_includes script, "positions.set(this.key, this.element.scrollTop)"
  end

  test "LY3-06 main can take the focus from the skip link and does not grab it on load" do
    get root_path

    assert_select "body > a[href='#conteudo']"
    assert_select "main#conteudo[tabindex='-1']:not([autofocus])"
    assert_includes declared("html[data-js] body>main:focus-visible"), "outline-offset:-2px"
  end

  test "LY3-07 inside the scroll frame the footer keeps its own layout, version included" do
    get root_path

    assert_select "body > footer .rd-legal > details.rd-legal__details + a.rd-legal__version"
    assert_includes declared(".rd-legal__details>summary"), "grid-area:1/3"
    assert_includes declared(".rd-legal a.rd-legal__version"), "grid-area:1/4"
    assert_includes declared(".rd-legal__details::details-content"), "grid-area:2/2/auto/4"
    [ ".rd-legal__details>summary", ".rd-legal a.rd-legal__version" ].each do |control|
      assert_includes declared(control), "background:var(--bg-surface-hover)"
      assert_includes declared(control), "padding:.35em .65em"
    end
    # The frame only caps the panel height; it has no other footer rule and the footer no scroll.
    assert_equal [ "html[data-js] .rd-legal__panel" ], frame.scan(/([^{}]*(?:rd-legal|footer)[^{}]*)\{/).flatten.map(&:strip)
    assert_no_match(/overflow/, declared("body>footer"))
  end

  private
    def compiled = @compiled ||= Rails.root.join("app/assets/builds/application.css").read.gsub(/\/\*.*?\*\//m, "").gsub(/:\s+/, ":")

    # The whole app-frame media block, matched by its braces.
    def frame
      start = compiled.index(FRAME) or flunk("frame media query missing")
      depth = 0
      (start...compiled.size).each do |i|
        depth += 1 if compiled[i] == "{"
        next unless compiled[i] == "}"
        depth -= 1
        return compiled[start..i] if depth.zero?
      end
    end

    # Declarations of every compiled rule that lists exactly this selector.
    def declared(selector)
      wanted = selector.gsub(/\s*>\s*/, ">")
      compiled.scan(/([^{}]+)\{([^{}]*)\}/).select do |list, _|
        list.split(/,(?![^()]*\))/).any? { _1.strip.gsub(/\s*>\s*/, ">") == wanted }
      end.map(&:last).join(";")
    end
end
