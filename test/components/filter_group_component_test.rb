require "test_helper"

class Components::FilterGroupComponentTest < ViewComponent::TestCase
  test "a fieldset card whose legend names the filter and whose body holds the chips (BSD-08)" do
    render_inline(Components::FilterGroupComponent.new(label: "Clãs")) { "chips" }

    assert_selector "fieldset.card.filter-group > legend.card-header", text: "Clãs"
    assert_selector "fieldset.card.filter-group > div.card-body.d-flex.flex-wrap.gap-2", text: "chips"
    assert_no_selector ".chips--scroll"
  end

  test "scroll adds chips--scroll to the body (BSD-08)" do
    render_inline(Components::FilterGroupComponent.new(label: "Artistas", scroll: true)) { "chips" }

    assert_selector "fieldset.card.filter-group > div.card-body.chips--scroll"
  end
end
