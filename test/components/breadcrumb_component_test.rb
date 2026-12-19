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

  test "the home breadcrumb shows the house icon followed by / Início (TAI-27)" do
    render_inline Components::BreadcrumbComponent.new

    item = page.find("li.breadcrumb-item.active[aria-current=page]")
    assert_equal %w[svg span span], item.all(:xpath, "./*").map(&:tag_name)
    assert item.has_selector?("svg.icon-house[aria-hidden=true]:first-child")
    assert_equal " / ", item.find(:xpath, "./span[1]", visible: :all).native.text
    assert_equal "true", item.find(:xpath, "./span[1]", visible: :all)["aria-hidden"]
    assert_equal "Início", item.find(:xpath, "./span[2]").text
    assert_nil item.find(:xpath, "./span[2]")["class"], "Início is visible text, no longer visually-hidden"
    assert_equal "/ Início", item.text.squish

    # Any other route keeps its trail: the home link still names itself with hidden text only.
    render_inline Components::BreadcrumbComponent.new(items: [ [ "Cripta", nil ] ])
    assert_selector "li:first-child a[href='/'] .visually-hidden", text: "Início", visible: :all
    assert_no_text "/ Início"
  end
end
