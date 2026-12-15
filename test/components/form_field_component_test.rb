require "test_helper"

class Components::FormFieldComponentTest < ViewComponent::TestCase
  test "label points at an input with type, value and name (BSD-06)" do
    render_inline Components::FormFieldComponent.new("user[email]", "a@b.c", label: "E-mail", type: :email)

    assert_selector "label.form-label[for=user_email]", text: "E-mail"
    assert_selector "input.form-control#user_email[type=email][name='user[email]'][value='a@b.c']"
  end

  test "description and error are linked by aria-describedby and the error invalidates the input (BSD-06)" do
    render_inline Components::FormFieldComponent.new("q", label: "Busca", description: "Dica", error: "Inválido")

    assert_selector "div.form-text#q-description", text: "Dica"
    assert_selector "div.invalid-feedback#q-error", text: "Inválido"
    assert_selector "input.form-control.is-invalid#q[aria-describedby='q-description q-error'][aria-invalid=true]"
  end

  test "only the description present is described and not invalid (BSD-06)" do
    render_inline Components::FormFieldComponent.new("q", label: "Busca", description: "Dica")

    assert_selector "input#q[aria-describedby=q-description]"
    assert_no_selector "input[aria-invalid]"
    assert_no_selector "input.is-invalid"
    assert_no_selector ".invalid-feedback"
  end

  test "without description or error there is no aria-describedby or aria-invalid (BSD-06)" do
    render_inline Components::FormFieldComponent.new("q", label: "Busca", id: "custom", class: "extra", required: true)

    assert_selector "label[for=custom]"
    assert_selector "input.form-control.extra#custom[required]"
    assert_no_selector "input[aria-describedby]"
    assert_no_selector "input[aria-invalid]"
    assert_no_selector ".form-text, .invalid-feedback"
  end
end
