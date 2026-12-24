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

    assert_selector "button.btn.btn-secondary", text: "Conteúdo"
  end

  test "each variant maps to its Bootstrap class (BSD-03)" do
    { primary: "btn-primary", secondary: "btn-secondary", outline: "btn-secondary", ghost: "btn-secondary", destructive: "btn-danger" }.each do |variant, css|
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

  test "a labelled button renders an aria-hidden svg before its text, which stays the accessible name (TAI-29)" do
    render_inline Components::ButtonComponent.new("Enviar", type: "submit", icon: :upload)

    button = page.native.at_css("button.btn.btn-primary[type=submit]")
    assert_equal %w[svg span], button.element_children.map(&:name)
    assert_equal "icon icon-upload", button.at_css("svg[aria-hidden=true][focusable=false]")["class"]
    assert_equal "Enviar", button.text
    assert_nil button["aria-label"]

    render_inline Components::ButtonComponent.new("Perfil", href: "/account", variant: :outline, size: :sm, icon: :person)

    link = page.native.at_css("a[href='/account']")
    assert_equal %w[btn btn-secondary btn-sm], link.classes
    assert_equal [ "svg", "span" ], link.element_children.map(&:name)
    assert_equal "Perfil", link.text
  end

  test "an icon-only button needs aria-label and title, and keeps both (TAI-29)" do
    render_inline Components::ButtonComponent.new(icon: :"log-out", variant: :ghost, title: "Sair da conta", aria: { label: "Sair" })

    button = page.native.at_css("button.btn[title='Sair da conta'][aria-label=Sair]")
    assert_equal %w[svg], button.element_children.map(&:name)
    assert_equal "", button.text
  end

  test "an icon-only button without aria-label and title raises (TAI-29)" do
    assert_raises(ArgumentError) { render_inline Components::ButtonComponent.new(icon: :"x-lg") }
    assert_raises(ArgumentError) { render_inline Components::ButtonComponent.new(icon: :"x-lg", title: "Fechar") }
    assert_raises(ArgumentError) { render_inline Components::ButtonComponent.new(icon: :"x-lg", aria: { label: "Fechar" }) }
    assert_raises(ArgumentError) { Components::ButtonComponent.new("Fechar", icon: :nope) }
  end

  # Replaces ui_helper_test.rb "an unknown variant or size is an error, not a silent default" (R11).
  test "the old default variant with an oversized button is an error, not a silent default (BSD-14)" do
    assert_raises(ArgumentError) { Components::ButtonComponent.new("x", variant: :default, size: :huge) }
    assert_raises(ArgumentError) { Components::ButtonComponent.new("x", variant: :default) }
    assert_raises(ArgumentError) { Components::ButtonComponent.new("x", size: :huge) }
    assert_nothing_raised { Components::ButtonComponent.new("x", variant: :primary, size: :lg) }
  end

  test "LAY-47 each variant emits its class, with size and icon kept, and an icon-only button still needs a label" do
    { primary: "btn-primary", secondary: "btn-secondary", outline: "btn-secondary", ghost: "btn-secondary", destructive: "btn-danger" }.each do |variant, css|
      render_inline Components::ButtonComponent.new("x", variant:, size: :sm, icon: :upload)

      assert_selector "button.btn.#{css}.btn-sm svg[aria-hidden=true]", count: 1
      assert_no_selector "[class*=btn-outline], .btn-link"
    end
    assert_raises(ArgumentError) { render_inline Components::ButtonComponent.new(icon: :upload, variant: :ghost) }
  end
end
