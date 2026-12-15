require "test_helper"

class Components::BadgeComponentTest < ViewComponent::TestCase
  test "each variant is a span.badge with its Bootstrap classes (BSD-05)" do
    { default: "text-bg-primary", secondary: "text-bg-secondary", outline: "border.border-secondary.text-body" }.each do |variant, css|
      render_inline Components::BadgeComponent.new("Novo", variant:)

      assert_selector "span.badge.#{css}", text: "Novo", count: 1
    end
  end

  test "a tone replaces the variant colors with library or crypt (BSD-05)" do
    render_inline Components::BadgeComponent.new("Biblioteca", tone: :library)
    assert_selector "span.badge.text-bg-library", text: "Biblioteca"
    assert_no_selector "span.text-bg-primary"

    render_inline Components::BadgeComponent.new("Cripta", variant: :secondary, tone: :crypt)
    assert_selector "span.badge.text-bg-crypt", text: "Cripta"
    assert_no_selector "span.text-bg-secondary"
  end

  test "an unknown variant or tone raises (BSD-05)" do
    assert_raises(ArgumentError) { Components::BadgeComponent.new("x", variant: :nope) }
    assert_raises(ArgumentError) { Components::BadgeComponent.new("x", tone: :nope) }
  end
end
