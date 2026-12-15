require "test_helper"

class Components::CardComponentTest < ViewComponent::TestCase
  test "slots render card-header with title and subtitle, card-body and card-footer (BSD-04)" do
    render_inline(Components::CardComponent.new) do |card|
      card.with_header(title: "Biblioteca", as: :h2, description: "Cartas de jogador")
      card.with_body { "Corpo" }
      card.with_footer { "Rodapé" }
    end

    assert_selector "div.card > div.card-header > h2.card-title", text: "Biblioteca"
    assert_selector "div.card > div.card-header > p.card-subtitle", text: "Cartas de jogador"
    assert_selector "div.card > div.card-body", text: "Corpo"
    assert_selector "div.card > div.card-footer", text: "Rodapé"
  end

  test "the title is an h3 by default and free content goes to card-body (BSD-04)" do
    render_inline(Components::CardComponent.new(class: "extra", id: "c")) do |card|
      card.with_header(title: "Título")
      "Conteúdo livre"
    end

    assert_selector "div.card.extra#c > div.card-header > h3.card-title", text: "Título"
    assert_no_selector ".card-subtitle"
    assert_selector "div.card > div.card-body", text: "Conteúdo livre"
    assert_no_selector ".card-footer"
  end

  test "a tone puts border-library or border-crypt on the card (BSD-04)" do
    render_inline(Components::CardComponent.new(tone: :library)) { "x" }
    assert_selector "div.card.border-library"

    render_inline(Components::CardComponent.new(tone: :crypt)) { "x" }
    assert_selector "div.card.border-crypt"
    assert_no_selector "div.card.border-library"
  end

  test "an unknown tone or heading level raises (BSD-04)" do
    assert_raises(ArgumentError) { Components::CardComponent.new(tone: :nope) }
    assert_raises(ArgumentError) do
      render_inline(Components::CardComponent.new) { |card| card.with_header(title: "x", as: :script) }
    end
  end
end
