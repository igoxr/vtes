require "test_helper"

class Components::ToggleChipComponentTest < ViewComponent::TestCase
  test "multiple renders a checkbox named x[] followed by its btn label (BSD-08)" do
    render_inline(Components::ToggleChipComponent.new(name: "clans", value: "Brujah", id: "clans-0", checked: true)) { "Brujah" }

    assert_selector "input.btn-check[type=checkbox][name='clans[]'][value=Brujah][id=clans-0][autocomplete=off][checked] + label.btn.btn-secondary.btn-sm[for=clans-0]", text: "Brujah"
  end

  test "single renders a radio with the plain name, unchecked by default (BSD-08)" do
    render_inline(Components::ToggleChipComponent.new(name: "set_mode", value: "", id: "set_mode-0", multiple: false)) { "Qualquer" }

    assert_selector "input.btn-check[type=radio][name=set_mode][value=''][id=set_mode-0]:not([checked]) + label.btn[for=set_mode-0]", text: "Qualquer"
  end

  test "LAY-53 the chip is a neutral .btn-secondary label, never the action crimson" do
    render_inline Components::ToggleChipComponent.new(name: "a[]", value: "x", id: "a-0")

    assert_selector "input.btn-check + label.btn.btn-secondary.btn-sm"
    assert_no_selector ".btn-primary, [class*=btn-outline]"
  end
end
