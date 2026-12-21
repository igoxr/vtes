require "test_helper"

class Deck::ListOverviewTest < ActiveSupport::TestCase
  setup do
    @user = users(:one)
    @vampire = Card.create!(id: 200_001, kind: :crypt, name: "Anson", card_type: "Vampire", crypt_group: "3")
    @action = Card.create!(id: 100_001, kind: :library, name: "Abactor", card_type: "Action")
  end

  def deck(crypt: 0, library: 0, public: false)
    Deck.create!(user: @user, name: "Deck", public:).tap do |deck|
      deck.deck_cards.create!(card: @vampire, quantity: crypt) if crypt.positive?
      deck.deck_cards.create!(card: @action, quantity: library) if library.positive?
    end
  end

  test "LAY-15 averages only the decks with cards in the section and counts public and legal ones" do
    overview = Deck::ListOverview.new([ deck(crypt: 12, library: 60, public: true), deck(crypt: 13), deck(library: 90, public: true), deck ])

    assert_equal 4, overview.total
    assert_equal 2, overview.public_count
    assert_equal 12.5, overview.crypt_average
    assert_equal 75.0, overview.library_average
    assert_equal 1, overview.legal_count
  end

  test "LAY-15 has no average without a card in the section or without decks" do
    [ Deck::ListOverview.new([]), Deck::ListOverview.new([ deck ]) ].each do |overview|
      assert_nil overview.crypt_average
      assert_nil overview.library_average
      assert_equal 0, overview.legal_count
    end
  end
end
