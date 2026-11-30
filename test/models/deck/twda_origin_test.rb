require "test_helper"

class Deck::TwdaOriginTest < ActiveSupport::TestCase
  setup do
    @deck = users(:one).decks.create!(name: "Copy")
  end

  def attributes(**overrides)
    { deck: @deck, twda_external_id: "10009", twda_name: "4 Tupdog",
      unrecognized_cards: 2, unrecognized_copies: 3 }.merge(overrides)
  end

  def stored(origin)
    Deck::TwdaOrigin.where(id: origin.id)
                    .pick(:unrecognized_cards, :unrecognized_copies, :twda_name, :twda_external_id)
  end

  test "the deck reads its origin, which needs no TWDA deck (USA-19)" do
    origin = Deck::TwdaOrigin.create!(attributes)

    assert_equal origin, Deck.find(@deck.id).twda_origin
    assert_nil origin.reload.twda_deck
  end

  { unrecognized_cards: 5, unrecognized_copies: 9, twda_name: "Other", twda_external_id: "1" }.each do |field, value|
    test "#{field} of a persisted origin cannot be updated (USA-15)" do
      origin = Deck::TwdaOrigin.create!(attributes)

      assert_raises(ActiveRecord::ReadonlyAttributeError) { origin.update!(field => value) }
      assert_equal [ 2, 3, "4 Tupdog", "10009" ], stored(origin)
    end
  end

  test "the database rejects negative cards and fewer copies than cards" do
    [ { unrecognized_cards: -1 }, { unrecognized_cards: 2, unrecognized_copies: 1 } ].each do |invalid|
      error = assert_raises(ActiveRecord::StatementInvalid) { Deck::TwdaOrigin.create!(attributes(**invalid)) }
      assert_match "deck_twda_origins_counts", error.message
    end
    assert_equal 0, Deck::TwdaOrigin.count
  end

  test "a deck has at most one origin" do
    Deck::TwdaOrigin.create!(attributes)

    assert_raises(ActiveRecord::RecordNotUnique) { Deck::TwdaOrigin.create!(attributes(twda_external_id: "1")) }
    assert_equal 1, Deck::TwdaOrigin.count
  end

  test "badge? is false with no unrecognized card and true from one" do
    assert_not Deck::TwdaOrigin.new(attributes(unrecognized_cards: 0, unrecognized_copies: 0)).badge?
    assert Deck::TwdaOrigin.new(attributes(unrecognized_cards: 1, unrecognized_copies: 1)).badge?
  end
end
