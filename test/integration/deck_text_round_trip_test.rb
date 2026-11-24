require "test_helper"

# Spec "Independent Test" of the text story (DECK-16, DECK-17): export a deck,
# import the text into an empty deck through the screens, compare the lines.
class DeckTextRoundTripTest < ActionDispatch::IntegrationTest
  setup do
    @one = users(:one)
    cards = [
      [ 200_001, :crypt, "Alan Sovereign", "3", false ],
      [ 200_002, :crypt, "Alan Sovereign", "3", true ],
      [ 200_003, :crypt, "Theo Bell", "2", false ],
      [ 200_004, :crypt, "Theo Bell", "2", true ],
      [ 200_005, :crypt, "Theo Bell", "6", false ],
      [ 200_006, :crypt, "Corine Marcón", "3", false ],
      [ 200_007, :crypt, "Lodin (Olaf Holte)", "4", false ],
      [ 100_001, :library, "Blood Doll", nil, false ],
      [ 100_002, :library, "419 Operation", nil, false ],
      [ 100_003, :library, "Khazar's Diary (Endless Night)", nil, false ],
      [ 100_004, :library, "Pentex™ Subversion", nil, false ]
    ].map do |id, kind, name, crypt_group, advanced|
      Card.create!(id:, kind:, name:, card_type: kind == :crypt ? "Vampire" : "Master", crypt_group:, advanced:)
    end
    Card.update_all("name_search = unaccent(name)")

    @source = Deck.create!(user: @one, name: "Round trip")
    cards.each_with_index { |card, index| @source.deck_cards.create!(card:, quantity: index + 1) }
    @target = Deck.create!(user: @one, name: "Empty")
  end

  def lines(deck)
    deck.deck_cards.order(:card_id).pluck(:card_id, :quantity)
  end

  test "an exported deck imports back into an empty deck with the same cards and quantities (DECK-17)" do
    sign_in_as @one

    get deck_export_path(@source, format: :txt)
    assert_response :success
    text = response.body.force_encoding(Encoding::UTF_8)
    # A repeated line of a card already listed must consolidate, not duplicate.
    text = text.sub(/^(\d+)x Blood Doll$/) { "#{$1.to_i - 1}x Blood Doll\n1x blood doll" }
    assert_includes text, "7x Blood Doll\n1x blood doll\n"

    post deck_import_path(@target), params: { text: }
    assert_response :success
    assert_select "span[style]", 0
    assert_select "select", 0

    post confirm_deck_import_path(@target), params: { text: }
    assert_redirected_to deck_path(@target)

    assert_equal lines(@source), lines(@target)
    assert_equal @source.deck_cards.count, @target.deck_cards.count
  end
end
