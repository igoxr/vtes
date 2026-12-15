require "test_helper"

class Components::DisciplineChipComponentTest < ViewComponent::TestCase
  def chip(selected: [], levels: %i[basic superior])
    render_inline Components::DisciplineChipComponent.new(name: "Animalism", abbrev: "ani", param: "disciplines", levels:, selected:)
  end

  # The box shown right before the label, the label's target and the visually hidden state.
  def shown_state
    boxes = page.all("input.btn-check:not([hidden])", visible: :all)
    assert_equal 1, boxes.size, "exactly one level box is shown"
    assert_selector "input.btn-check:not([hidden]) + label.btn", visible: :all
    [ boxes.first[:value], boxes.first.checked?, page.find("label.btn")[:for], page.find(".visually-hidden", visible: :all).text(:all) ]
  end

  test "one chip holds the cycle unselected, basic, superior in order, each state on its own box (LRF-04)" do
    chip
    assert_selector "span.discipline-chip[data-controller=discipline-chip]"
    order = page.all("input.btn-check", visible: :all).sort_by { _1["data-index"].to_i }.map { _1[:value] }
    assert_equal %w[ani ANI], order
    assert_selector "input.btn-check[data-action='change->discipline-chip#advance']", count: 2, visible: :all
    assert_equal [ "ani", false, "disciplines-ani", "não selecionado" ], shown_state

    chip(selected: [ "ani" ])
    assert_equal [ "ani", true, "disciplines-ani", "básico" ], shown_state
    assert_selector "input[value=ANI][hidden]:not([checked])", visible: :all

    chip(selected: [ "ANI" ])
    assert_equal [ "ANI", true, "disciplines-ANI", "superior" ], shown_state
    assert_selector "input[value=ani][hidden]:not([checked])", visible: :all
  end

  test "basic and superior show only the name, the glyph of the state changes (LRF-05)" do
    { [ "ani" ] => "i", [ "ANI" ] => "I" }.each do |selected, glyph|
      chip(selected:)

      assert_selector "label.btn span.icon.icon--discipline[aria-hidden=true]", text: glyph, exact_text: true
      label = page.find("label.btn").native.dup
      label.css(".visually-hidden").each(&:remove)
      assert_equal "#{glyph} Animalism", label.text.squish
      assert_no_text "(superior)"
    end
  end

  test "every state is exposed as accessible text and submits the filter's codes (LRF-06)" do
    { [] => [ "não selecionado", [] ], [ "ani" ] => [ "básico", [ "ani" ] ], [ "ANI" ] => [ "superior", [ "ANI" ] ] }.each do |selected, (state, submitted)|
      chip(selected:)

      assert_selector "label.btn .visually-hidden", text: state, exact_text: true, visible: :all
      assert_equal submitted, page.all("input[type=checkbox][name='disciplines[]'][checked]", visible: :all).map { _1[:value] }
    end
    assert_selector "span.discipline-chip[data-discipline-chip-none-value='não selecionado']"
    assert_selector "input[data-level-label=básico][value=ani]", visible: :all
    assert_selector "input[data-level-label=superior][value=ANI]", visible: :all
  end

  test "a chip offers only the levels the data has (LRF-07)" do
    chip(levels: %i[basic])

    assert_selector "input.btn-check", count: 1, visible: :all
    assert_selector "input[value=ani]"
    assert_no_selector "input[value=ANI]", visible: :all

    chip(levels: %i[basic], selected: [ "ANI" ])
    assert_no_selector "input[checked]", visible: :all

    assert_raises(ArgumentError) { chip(levels: %i[basic inferior]) }
  end

  test "without a param the chip only reads one fixed level, with its glyph and accessible level (LRF-02)" do
    render_inline Components::DisciplineChipComponent.new(name: "Auspex", abbrev: "aus", level: :superior)

    assert_selector "span.discipline-chip.badge span.icon--discipline[aria-hidden=true]", text: "A", exact_text: true
    assert_selector "span.discipline-chip .visually-hidden", text: "superior", visible: :all
    assert_no_selector "input, label", visible: :all
    assert_no_selector "[data-controller]"
  end
end
