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
    ban!(@cards[:filler], 2030)
    @deck.reclassify_strategy!
    assert_equal [ "ineligible", nil ], state

    Banlist::Entry.delete_all
    ban!(@cards[:vampire], 1999)
    @deck.reclassify_strategy!
    assert_equal [ "ineligible", nil ], state

    Banlist::Entry.delete_all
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

  test "FMT-23 a card on the current banlist makes the deck ineligible and names it" do
    @deck.replace_lines!(bleed_deck_quantities)
    ban!(@cards[:filler])

    classification = Deck::StrategyClassification.new(@deck)
    classification.call

    assert_equal [ "ineligible", nil ], state
    assert_equal [ "Cartas banidas: #{@cards[:filler].name}" ], classification.problems
  end

  test "FMT-26 a deck holding a retired card is ineligible" do
    @deck.replace_lines!(bleed_deck_quantities)
    @cards[:filler].update!(retired_at: Time.current)

    @deck.reclassify_strategy!

    assert_equal [ "ineligible", nil ], state
  end

  test "FMT-28 without a banlist the classification fails with an explicit error" do
    @deck.replace_lines!(bleed_deck_quantities)
    Banlist::Entry.delete_all
    Banlist.delete_all

    error = assert_raises(Banlist::NotLoaded) { @deck.reclassify_strategy! }
    assert_match "no banlist loaded", error.message
  end
end

# Real commits from two threads: each write must classify every line committed
# before it, so no write leaves a stale category (STRAT-27, STRAT-31).
class Deck::StrategyClassificationConcurrencyTest < ActiveSupport::TestCase
  self.use_transactional_tests = false

  CARD_IDS = [ 990_101, 990_102, 990_103 ].freeze

  setup do
    @vampire = Card.create!(id: CARD_IDS[0], kind: :crypt, name: "Race Vampire", card_type: "Vampire", crypt_group: "3", capacity: 5)
    @bleed = Card.create!(id: CARD_IDS[1], kind: :library, name: "Race Bleed", card_type: "Action", text: "+1 bleed.")
    @filler = Card.create!(id: CARD_IDS[2], kind: :library, name: "Race Filler", card_type: "Master", text: "Unique.")
  end

  teardown do
    Deck.where(name: "Race deck").delete_all
    Card.where(id: CARD_IDS).delete_all
  end

  # Runs both writes at once. Each classification first reads the lines, then
  # waits until the other write has reached the same point or 1 s has passed
  # (it is blocked on the deck lock), so without the lock both read before
  # either commits.
  def race(*writes)
    arrived = Queue.new
    go = Queue.new
    original = Deck::StrategyClassification.instance_method(:call)
    Deck::StrategyClassification.define_method(:call) do
      send(:lines)
      arrived << true
      go.pop
      original.bind_call(self)
    end
    threads = writes.map { |write| Thread.new { ActiveRecord::Base.connection_pool.with_connection { write.call } } }
    arrived.pop(timeout: 10)
    arrived.pop(timeout: 1)
    writes.size.times { go << true }
    threads.each { _1.join(10) }
  ensure
    Deck::StrategyClassification.define_method(:call, original)
  end

  def library58_deck
    deck = Deck.create!(user: users(:one), name: "Race deck")
    deck.replace_lines!(@vampire.id => 12, @bleed.id => 20, @filler.id => 38)
    assert_equal "ineligible", deck.reload.strategy_state
    deck
  end

  test "STRAT-27 two concurrent line updates of the same deck leave the category of the final lines" do
    deck = library58_deck

    race(-> { DeckCard.find_by!(deck:, card: @filler).update!(quantity: 39) },
         -> { DeckCard.find_by!(deck:, card: @bleed).update!(quantity: 21) })

    assert_equal 60, DeckCard.where(deck:, card: [ @bleed, @filler ]).sum(:quantity)
    assert_equal "classified", deck.reload.strategy_state
  end

  test "STRAT-27 a concurrent add and line removal of the same deck leave the category of the final lines" do
    deck = library58_deck
    extra = DeckCard.create!(deck:, card: Card.create!(id: 990_104, kind: :library, name: "Race Extra", card_type: "Master"), quantity: 1)
    assert_equal "ineligible", deck.reload.strategy_state

    race(-> { DeckCard.add(deck: Deck.find(deck.id), card: @filler, quantity: 2) },
         -> { DeckCard.find(extra.id).destroy! })

    assert_equal 60, DeckCard.where(deck:).joins(:card).where(cards: { kind: "library" }).sum(:quantity)
    assert_equal "classified", deck.reload.strategy_state
  ensure
    Deck.where(name: "Race deck").delete_all
    Card.where(id: 990_104).delete_all
  end
end
