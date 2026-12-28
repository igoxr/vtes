require "test_helper"

class DeckValidationScreensTest < ActionDispatch::IntegrationTest
  setup do
    sign_in_as users(:one)
    @deck = users(:one).decks.create!(name: "Sem regras")
  end

  test "FMT-13 the screens say the deck could not be validated and never call it legal" do
    Format::Ruleset.update_all(current: false)

    get deck_path(@deck)
    assert_select ".deck-badge--illegal", text: "Não validado"
    assert_select ".deck-badge--legal", count: 0
    assert_select ".deck-legality-messages li", text: /Não foi possível validar o deck/

    get decks_path
    assert_select "td", text: "Não validado"
    assert_select "td", text: "Legal", count: 0
  end
end
