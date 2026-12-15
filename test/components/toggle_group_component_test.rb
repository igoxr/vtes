require "test_helper"

class Components::ToggleGroupComponentTest < ViewComponent::TestCase
  OPTIONS = [ [ "Biblioteca", "library" ], [ "Cripta", "crypt" ] ].freeze

  test "multiple is a labelled btn-group of checkboxes with the selected ones checked (BSD-08)" do
    render_inline Components::ToggleGroupComponent.new("kind", OPTIONS, [ "library" ], label: "Tipo")

    assert_selector "div.btn-group[role=group][aria-label=Tipo]"
    assert_selector "input.btn-check[type=checkbox][name='kind[]']", count: 2
    assert_selector "input[value=library][checked] + label.btn[for=kind-0]", text: "Biblioteca"
    assert_selector "input[value=crypt]:not([checked]) + label.btn[for=kind-1]", text: "Cripta"
  end

  test "single is a radio group sharing the plain name (BSD-08)" do
    render_inline Components::ToggleGroupComponent.new("kind", OPTIONS, "crypt", label: "Tipo", type: :single)

    assert_selector "input.btn-check[type=radio][name=kind]", count: 2
    assert_selector "input[type=radio][value=crypt][checked]", count: 1
    assert_selector "input[type=radio][value=library]:not([checked])"
  end

  test "ids come from the index, so values that differ only by case do not collide (BSD-08)" do
    render_inline Components::ToggleGroupComponent.new("disciplines[]", [ [ "ani", "ani" ], [ "ANI", "ANI" ] ], [])

    ids = page.all("input").map { _1[:id] }
    assert_equal ids.uniq, ids
    assert_equal 2, ids.size
    assert_raises(ArgumentError) { Components::ToggleGroupComponent.new("x", OPTIONS, [], type: :nope) }
  end
end
