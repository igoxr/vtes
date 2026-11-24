require "test_helper"

class Deck::CollectionComparisonTest < ActiveSupport::TestCase
  setup do
    @user = users(:one)
    @other = users(:two)
    @deck = Deck.create!(user: @user, name: "Deck A")
    @vampire = Card.create!(id: 200_001, kind: :crypt, name: "Alan Sovereign", card_type: "Vampire")
    @action = Card.create!(id: 100_001, kind: :library, name: "Abactor", card_type: "Action")
    @old_set = CardSet.create!(abbrev: "Jyhad", vekn_id: 1, release_date: Date.new(1994, 8, 16))
    @new_set = CardSet.create!(abbrev: "V5", vekn_id: 2, release_date: Date.new(2020, 11, 30))
  end

  def own(card, set, quantity, user: @user, condition: "", language: "")
    printing = Printing.find_or_create_by!(card:, card_set: set)
    CollectionItem.create!(user:, printing:, quantity:, condition:, language:)
    printing
  end

  def comparison(user = @user)
    Deck::CollectionComparison.new(@deck, user)
  end

  def row_for(card, user = @user)
    comparison(user).rows.find { _1.card == card }
  end

  test "missing is required minus owned, never below zero (DECK-21)" do
    @deck.deck_cards.create!(card: @action, quantity: 3)

    own(@action, @old_set, 1)
    row = row_for(@action)
    assert_equal [ 3, 1, 2 ], [ row.required, row.owned, row.missing ]
    assert_equal "library", row.section

    own(@action, @new_set, 4)
    row = row_for(@action)
    assert_equal [ 3, 5, 0 ], [ row.required, row.owned, row.missing ]
  end

  test "a card not owned shows zero owned and everything missing (DECK-21)" do
    @deck.deck_cards.create!(card: @vampire, quantity: 3)

    row = row_for(@vampire)
    assert_equal [ 3, 0, 3 ], [ row.required, row.owned, row.missing ]
    assert_empty row.printings
  end

  test "another user's items are never counted (DECK-21)" do
    @deck.deck_cards.create!(card: @action, quantity: 3)
    own(@action, @old_set, 7, user: @other)

    assert_equal 0, row_for(@action).owned
    assert_equal 7, row_for(@action, @other).owned
  end

  test "owned sums printings, conditions and languages, listed once per printing by release date (DECK-22)" do
    @deck.deck_cards.create!(card: @action, quantity: 10)
    recent = own(@action, @new_set, 2)
    old = own(@action, @old_set, 1, condition: "near_mint")
    own(@action, @old_set, 3, condition: "damaged", language: "pt")

    row = row_for(@action)
    assert_equal 6, row.owned
    assert_equal 4, row.missing
    assert_equal [ [ old, 4 ], [ recent, 2 ] ], row.printings.map { [ _1.printing, _1.quantity ] }
    assert_equal "Jyhad", row.printings.first.printing.card_set.abbrev
  end

  test "totals per section sum required, owned capped at required, and missing" do
    second = Card.create!(id: 100_002, kind: :library, name: "Bum's Rush", card_type: "Action")
    @deck.deck_cards.create!(card: @vampire, quantity: 12)
    @deck.deck_cards.create!(card: @action, quantity: 3)
    @deck.deck_cards.create!(card: second, quantity: 2)
    own(@vampire, @new_set, 5)
    own(@action, @new_set, 9) # surplus of 6 must not cover the other card
    totals = comparison.totals

    assert_equal Deck::CollectionComparison::Totals.new(required: 12, owned: 5, missing: 7), totals["crypt"]
    assert_equal Deck::CollectionComparison::Totals.new(required: 5, owned: 3, missing: 2), totals["library"]
  end

  test "rows list crypt first, then cards by name; an empty deck has zero totals" do
    empty = comparison
    assert_empty empty.rows
    assert_equal Deck::CollectionComparison::Totals.new(required: 0, owned: 0, missing: 0), empty.totals["library"]

    second = Card.create!(id: 100_002, kind: :library, name: "Aaron's Feeding Razor", card_type: "Equipment")
    @deck.deck_cards.create!(card: @action, quantity: 1)
    @deck.deck_cards.create!(card: second, quantity: 1)
    @deck.deck_cards.create!(card: @vampire, quantity: 1)

    assert_equal [ @vampire, second, @action ], comparison.rows.map(&:card)
  end

  test "query count does not grow with the number of lines" do
    @deck.deck_cards.create!(card: @action, quantity: 1)
    own(@action, @old_set, 1)
    assert_queries_count(4) { comparison.rows }

    20.times do |index|
      card = Card.create!(id: 110_000 + index, kind: :library, name: "Card #{index}", card_type: "Action")
      @deck.deck_cards.create!(card:, quantity: 2)
      own(card, index.even? ? @old_set : @new_set, 1)
    end
    assert_queries_count(4) { comparison.rows }
  end
end
