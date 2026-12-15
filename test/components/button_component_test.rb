require "test_helper"

class Components::ButtonComponentTest < ViewComponent::TestCase
  test "a button is type=button with btn btn-primary by default (BSD-03)" do
    render_inline Components::ButtonComponent.new("Buscar")

    assert_selector "button.btn.btn-primary[type=button]", text: "Buscar", count: 1
    assert_no_selector "a"
  end

  test "an href renders a link, with no type (BSD-03)" do
    render_inline Components::ButtonComponent.new("Ver", href: "/cards", variant: :secondary)

    assert_selector "a.btn.btn-secondary[href='/cards']", text: "Ver"
    assert_no_selector "button"
    assert_no_selector "a[type]"
  end

  test "type submit, disabled, class and data attributes are preserved (BSD-03)" do
    render_inline Components::ButtonComponent.new("Enviar", type: "submit", disabled: true, class: "extra", data: { action: "sidebar#close" })

    assert_selector "button.btn.btn-primary.extra[type=submit][disabled][data-action='sidebar#close']"
  end

  test "block content replaces the label (BSD-03)" do
    render_inline(Components::ButtonComponent.new(variant: :outline)) { "Conteúdo" }

    assert_selector "button.btn.btn-outline-secondary", text: "Conteúdo"
  end

  test "each variant maps to its Bootstrap class (BSD-03)" do
    { primary: "btn-primary", secondary: "btn-secondary", outline: "btn-outline-secondary", ghost: "btn-link", destructive: "btn-danger" }.each do |variant, css|
      render_inline Components::ButtonComponent.new("x", variant:)

      assert_selector "button.btn.#{css}", count: 1
    end
  end

  test "each size maps to its Bootstrap class (BSD-03)" do
    render_inline Components::ButtonComponent.new("x", size: :sm)
    assert_selector "button.btn.btn-sm"

    render_inline Components::ButtonComponent.new("x", size: :default)
    assert_no_selector "button.btn-sm, button.btn-lg"

    render_inline Components::ButtonComponent.new("x", size: :lg)
    assert_selector "button.btn.btn-lg"
  end

  test "an unknown variant or size raises, including the old kit's default (BSD-03)" do
    assert_raises(ArgumentError) { Components::ButtonComponent.new("x", variant: :default) }
    assert_raises(ArgumentError) { Components::ButtonComponent.new("x", variant: :nope) }
    assert_raises(ArgumentError) { Components::ButtonComponent.new("x", size: :huge) }
  end

  # Replaces ui_helper_test.rb "an unknown variant or size is an error, not a silent default" (R11).
  test "the old default variant with an oversized button is an error, not a silent default (BSD-14)" do
    assert_raises(ArgumentError) { Components::ButtonComponent.new("x", variant: :default, size: :huge) }
    assert_raises(ArgumentError) { Components::ButtonComponent.new("x", variant: :default) }
    assert_raises(ArgumentError) { Components::ButtonComponent.new("x", size: :huge) }
    assert_nothing_raised { Components::ButtonComponent.new("x", variant: :primary, size: :lg) }
  end
end
