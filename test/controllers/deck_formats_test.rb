require "test_helper"

class DeckFormatsTest < ActionDispatch::IntegrationTest
  setup do
    reset_strategy_config!
    sign_in_as users(:one)
    @limited = create_limited_format
    @vampire = Card.create!(id: 200_950, kind: :crypt, name: "Format Vampire", name_search: "Format Vampire", card_type: "Vampire", crypt_group: "3")
    @master = Card.create!(id: 100_950, kind: :library, name: "Format Master", name_search: "Format Master", card_type: "Master")
    @deck = users(:one).decks.create!(name: "Quarenta", deck_format: @limited)
    @deck.replace_lines!(@vampire.id => 12, @master.id => 40)
  end

  def standard_deck
    users(:one).decks.create!(name: "Sem formato").tap { _1.replace_lines!(@vampire.id => 12, @master.id => 40) }
  end

  test "FMT-05 a deck with a format is validated by that format's ruleset" do
    get deck_path(@deck)

    assert_select ".deck-badge--legal"
  end

  test "FMT-11 a deck with no format is validated by Standard on the page, the preview and the list" do
    deck = standard_deck

    get deck_path(deck)
    assert_select ".deck-legality-messages li", text: "A biblioteca tem 40 cartas; o mínimo é 60."

    post deck_import_path(deck), params: { text: "Crypt\n12x Format Vampire\nLibrary\n40x Format Master\n" }
    assert_select "li", text: "A biblioteca tem 40 cartas; o mínimo é 60."

    get decks_path
    assert_select "tr", text: /Sem formato.*Ilegal/m
    assert_select "tr", text: /Quarenta.*Legal/m
  end

  test "FMT-12 the preview, the list, the classification and the suggestions use the deck's ruleset" do
    post deck_import_path(@deck), params: { text: "Crypt\n12x Format Vampire\nLibrary\n40x Format Master\n" }
    assert_select "p", text: "Deck legal"

    assert Deck::StrategyClassification.new(@deck).eligible?
    assert_not Deck::StrategyClassification.new(standard_deck).eligible?

    mixed = users(:one).decks.create!(name: "Grupos", deck_format: @limited)
    far = Card.create!(id: 200_951, kind: :crypt, name: "Far Vampire", card_type: "Vampire", crypt_group: "7")
    mixed.replace_lines!(@vampire.id => 6, far.id => 6, @master.id => 40)
    assert_not Deck::Suggestions.new(mixed, users(:one), legal_groups: "1").illegal_crypt_notice?
  end

  test "FMT-12 changing the format reclassifies the strategy under the new ruleset" do
    assert_equal "classified", @deck.reload.strategy_state

    patch deck_path(@deck), params: { deck: { name: @deck.name, format_id: formats(:standard).id } }

    assert_equal "ineligible", @deck.reload.strategy_state
  end

  test "FMT-16 the form offers the formats and saves the choice on create and edit" do
    get new_deck_path
    assert_select "select[name=?] option", "deck[format_id]", 2
    assert_select "select[name=?] option[selected]", "deck[format_id]", text: "V:EKN Standard Constructed"

    post decks_path, params: { deck: { name: "Novo", format_id: @limited.id } }
    deck = users(:one).decks.find_by!(name: "Novo")
    assert_equal @limited, deck.deck_format

    get edit_deck_path(deck)
    assert_select "select[name=?] option[selected]", "deck[format_id]", text: "Limited de teste"
    patch deck_path(deck), params: { deck: { name: "Novo", format_id: formats(:standard).id } }
    assert_equal formats(:standard), deck.reload.deck_format
  end

  test "FMT-16 a format that does not exist is refused on the form" do
    assert_no_difference -> { Deck.count } do
      post decks_path, params: { deck: { name: "Forjado", format_id: 999_999 } }
    end

    assert_response :unprocessable_content
    patch deck_path(@deck), params: { deck: { name: @deck.name, format_id: 999_999 } }
    assert_response :unprocessable_content
    assert_equal @limited, @deck.reload.deck_format
  end
end
