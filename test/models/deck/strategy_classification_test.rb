require "test_helper"

class Deck::StrategyClassificationTest < ActiveSupport::TestCase
  setup do
    reset_strategy_config!
    @deck = Deck.create!(user: users(:one), name: "Bleeder")
    @cards = strategy_deck_cards
  end

  def state(deck = @deck)
    deck = Deck.find(deck.id)
    [ deck.strategy_state, deck.auto_strategy&.key ]
  end

  def line(card) = @deck.deck_cards.find_by!(card:)

  test "STRAT-25 a legal deck with no banned card is classified with the active configuration" do
    @deck.replace_lines!(bleed_deck_quantities)

    assert_equal [ "classified", "bleed" ], state
  end

  test "STRAT-25 a deck breaking crypt size, library size or crypt groups is ineligible" do
    vampire, bleed, filler = @cards.values_at(:vampire, :bleed, :filler)
    far = Card.create!(id: 200_902, kind: :crypt, name: "Far Vampire", card_type: "Vampire", crypt_group: "5")

    { "crypt 11" => { vampire.id => 11, bleed.id => 20, filler.id => 40 },
      "library 59" => { vampire.id => 12, bleed.id => 20, filler.id => 39 },
      "library 91" => { vampire.id => 12, bleed.id => 20, filler.id => 71 },
      "groups 3 and 5" => { vampire.id => 11, far.id => 1, bleed.id => 20, filler.id => 40 } }.each do |label, quantities|
      @deck.replace_lines!(quantities)
      assert_equal [ "ineligible", nil ], state, label
    end
  end

  test "STRAT-25 consecutive groups, an ANY group and a library of 90 stay eligible" do
    next_group = Card.create!(id: 200_903, kind: :crypt, name: "Next Vampire", card_type: "Vampire", crypt_group: "4")
    any = Card.create!(id: 200_904, kind: :crypt, name: "Any Vampire", card_type: "Vampire", crypt_group: "ANY")
    vampire, bleed, filler = @cards.values_at(:vampire, :bleed, :filler)

    @deck.replace_lines!(vampire.id => 10, next_group.id => 1, any.id => 1, bleed.id => 20, filler.id => 70)

    assert_equal [ "classified", "bleed" ], state
  end

  test "STRAT-25 any nonempty banned value, in the crypt or the library and whatever the year, makes the deck ineligible" do
    @deck.replace_lines!(bleed_deck_quantities)
    @cards[:filler].update!(banned: "2030")
    @deck.reclassify_strategy!
    assert_equal [ "ineligible", nil ], state

    @cards[:filler].update!(banned: "")
    @cards[:vampire].update!(banned: "1999")
    @deck.reclassify_strategy!
    assert_equal [ "ineligible", nil ], state

    @cards[:vampire].update!(banned: nil)
    @deck.reclassify_strategy!
    assert_equal [ "classified", "bleed" ], state
  end

  test "STRAT-25 an ineligible deck is marked without calling the classifier" do
    illegal = bleed_deck_quantities.merge(@cards[:vampire].id => 11)

    with_failing_strategy_config { @deck.replace_lines!(illegal) }

    assert_equal [ "ineligible", nil ], state
  end

  test "STRAT-27 adding, changing and removing a line recomputes the category with the active configuration" do
    @deck.replace_lines!(bleed_deck_quantities.except(@cards[:filler].id))
    assert_equal [ "ineligible", nil ], state

    DeckCard.add(deck: @deck, card: @cards[:filler], quantity: 40)
    assert_equal [ "classified", "bleed" ], state

    line(@cards[:filler]).update!(quantity: 39)
    assert_equal [ "ineligible", nil ], state

    line(@cards[:filler]).update!(quantity: 40)
    strategy("bleed").update!(active: false)
    line(@cards[:bleed]).update!(quantity: 21)
    assert_equal [ "classified", nil ], state

    line(@cards[:bleed]).destroy!
    assert_equal [ "ineligible", nil ], state
  end

  test "STRAT-27 an ineligible deck keeps its manual correction suspended and resumes it when eligible again" do
    @deck.replace_lines!(bleed_deck_quantities)
    @deck.update_columns(strategy_corrected: true, corrected_strategy_id: strategy("vote").id)
    assert_equal [ strategy("vote"), true ], [ Deck.find(@deck.id).effective_strategy, Deck.find(@deck.id).strategy_corrected? ]

    line(@cards[:filler]).update!(quantity: 39)
    deck = Deck.find(@deck.id)
    assert_equal [ "ineligible", nil, true, strategy("vote").id ],
                 [ deck.strategy_state, deck.auto_strategy_id, deck[:strategy_corrected], deck.corrected_strategy_id ]
    assert_equal [ false, nil, false ], [ deck.strategy_visible?, deck.effective_strategy, deck.strategy_corrected? ]

    line(@cards[:filler]).update!(quantity: 40)
    deck = Deck.find(@deck.id)
    assert_equal [ "classified", "bleed", true ], [ deck.strategy_state, deck.auto_strategy.key, deck.strategy_visible? ]
    assert_equal [ strategy("vote"), true ], [ deck.effective_strategy, deck.strategy_corrected? ]
  end

  test "STRAT-31 a classifier failure in DeckCard.add rolls back the line and the category together" do
    @deck.replace_lines!(bleed_deck_quantities)
    before = @deck.deck_cards.order(:card_id).pluck(:card_id, :quantity)

    with_failing_strategy_config do
      assert_raises(RuntimeError) { DeckCard.add(deck: @deck, card: @cards[:bleed], quantity: 1) }
    end

    assert_equal before, @deck.deck_cards.order(:card_id).pluck(:card_id, :quantity)
    assert_equal [ "classified", "bleed" ], state
  end

  test "STRAT-31 a classifier failure in replace_lines! rolls back the lines and the category together" do
    @deck.replace_lines!(bleed_deck_quantities)
    before = @deck.deck_cards.order(:card_id).pluck(:card_id, :quantity)

    with_failing_strategy_config do
      assert_raises(RuntimeError) { @deck.replace_lines!(bleed_deck_quantities.merge(@cards[:bleed].id => 30)) }
    end

    assert_equal before, @deck.deck_cards.order(:card_id).pluck(:card_id, :quantity)
    assert_equal [ "classified", "bleed" ], state
  end
end
