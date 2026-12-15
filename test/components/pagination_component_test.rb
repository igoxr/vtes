require "test_helper"

class Components::PaginationComponentTest < ViewComponent::TestCase
  def pagination(**urls)
    Components::PaginationComponent.new(label: "Paginação", previous_label: "Anterior", next_label: "Próxima", **urls)
  end

  test "both links render in a labelled nav with their URLs and labels (BSD-11)" do
    render_inline pagination(previous_url: "/p?page=1", next_url: "/p?page=3")

    assert_selector "nav[aria-label='Paginação'] > ul.pagination > li.page-item", count: 2
    assert_selector "li.page-item:first-child > a.page-link[href='/p?page=1']", text: "Anterior"
    assert_selector "li.page-item:last-child > a.page-link[href='/p?page=3']", text: "Próxima"
  end

  test "a nil previous or next URL omits that link (BSD-11)" do
    render_inline pagination(next_url: "/p?page=2")
    assert_selector "a.page-link", count: 1
    assert_selector "a.page-link[href='/p?page=2']", text: "Próxima"
    assert_no_text "Anterior"

    render_inline pagination(previous_url: "/p?page=1")
    assert_selector "a.page-link", count: 1
    assert_no_text "Próxima"
  end
end
