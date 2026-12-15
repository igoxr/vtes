require "test_helper"

class Components::NavTabsComponentTest < ViewComponent::TestCase
  ITEMS = [ [ "Todos", "/a", false ], [ "Novos", "/b", true ], [ "Erros", "/c", false ] ].freeze

  test "a labelled nav of nav-link anchors in nav-tabs, with only the current marked (BSD-07)" do
    render_inline Components::NavTabsComponent.new(ITEMS, label: "Filtro")

    assert_selector "nav[aria-label=Filtro] > .nav.nav-tabs > a.nav-link", count: 3
    assert_selector "a.nav-link.active[aria-current=page][href='/b']", text: "Novos", count: 1
    assert_selector "[aria-current]", count: 1
    assert_selector "a.nav-link:not(.active):not([aria-current])", count: 2
    assert_no_selector "[role=tab], [role=tablist]"
  end

  test "pills style uses nav-pills (BSD-07)" do
    render_inline Components::NavTabsComponent.new(ITEMS, label: "Filtro", style: :pills)

    assert_selector "nav > .nav.nav-pills"
    assert_no_selector ".nav-tabs"
    assert_raises(ArgumentError) { Components::NavTabsComponent.new(ITEMS, label: "x", style: :nope) }
  end
end
