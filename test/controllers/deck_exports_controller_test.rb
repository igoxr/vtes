require "test_helper"

class DeckExportsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @one = users(:one)
    @two = users(:two)
    @deck = Deck.create!(user: @one, name: "Nosferatu Bleed")
    @deck.deck_cards.create!(card: Card.create!(id: 200_001, kind: :crypt, name: "Corine Marcón", card_type: "Vampire", crypt_group: "3"), quantity: 2)
    @deck.deck_cards.create!(card: Card.create!(id: 100_001, kind: :library, name: "Blood Doll", card_type: "Master"), quantity: 4)
  end

  test "the owner downloads the canonical text as a UTF-8 attachment (DECK-16)" do
    sign_in_as @one
    get deck_export_path(@deck, format: :txt)

    assert_response :success
    assert_equal "text/plain; charset=utf-8", response.content_type
    assert_match(/attachment; filename="nosferatu-bleed\.txt"/, response.headers["Content-Disposition"])
    assert_equal Deck::TextExport.new(@deck).to_s, response.body.force_encoding(Encoding::UTF_8)
    assert_includes response.body, "2x Corine Marcón (G3)\n"
    assert_includes response.body, "4x Blood Doll\n"
  end

  test "a name without letters falls back to the deck id in the file name (DECK-16)" do
    @deck.update!(name: "!!!")
    sign_in_as @one
    get deck_export_path(@deck, format: :txt)

    assert_match(/attachment; filename="deck-#{@deck.id}\.txt"/, response.headers["Content-Disposition"])
  end

  test "the deck page links to the export" do
    sign_in_as @one
    get deck_path(@deck)

    assert_select "a[href=?]", deck_export_path(@deck, format: :txt), "Exportar texto"
  end

  test "another user gets 404 for a private deck (DECK-06)" do
    sign_in_as @two
    get deck_export_path(@deck, format: :txt)

    assert_response :not_found
  end

  test "without a session it redirects to sign-in (DECK-05)" do
    get deck_export_path(@deck, format: :txt)

    assert_redirected_to new_session_path
  end
end
