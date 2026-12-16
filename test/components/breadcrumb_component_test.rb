require "test_helper"

class Components::BreadcrumbComponentTest < ViewComponent::TestCase
  test "home first as a house link, linked ancestors, text ancestors without a page, the current page last (LRF-22)" do
    render_inline Components::BreadcrumbComponent.new(items: [ [ "Acesso", nil ], [ "Meus decks", "/decks" ], [ "Novo deck", "/ignored" ] ])

    assert_selector "nav.breadcrumb-trail[aria-label=Trilha] ol.breadcrumb li.breadcrumb-item", count: 4
    assert_selector "li:first-child a[href='/'] svg.icon-house[aria-hidden=true]"
    assert_selector "li:first-child a .visually-hidden", text: "Início", visible: :all
    assert_selector "li:nth-child(2)", text: "Acesso"
    assert_no_selector "li:nth-child(2) a"
    assert_selector "li:nth-child(3) a[href='/decks']", text: "Meus decks"
    assert_selector "li:last-child.active[aria-current=page]", text: "Novo deck"
    assert_no_selector "li:last-child a"
  end

  test "with no items the home is the current page, without a link (LRF-22)" do
    render_inline Components::BreadcrumbComponent.new

    assert_selector "li.breadcrumb-item", count: 1
    assert_selector "li.active[aria-current=page] svg.icon-house"
    assert_no_selector "a"
  end
end
