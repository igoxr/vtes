require "test_helper"

# A signal that times out while a deck is written refuses the write (SRC-26).
class StrategySignalTimeoutTest < ActionDispatch::IntegrationTest
  setup do
    reset_strategy_config!
    @user = users(:one)
    @cards = strategy_deck_cards
    @deck = @user.decks.create!(name: "Sangria")
    @deck.replace_lines!(bleed_deck_quantities)
    assert_equal strategy("bleed"), @deck.reload.auto_strategy
    sign_in_as @user
  end

  test "SRC-26 refuses adding a card and returns to the card page" do
    assert_refused card_path(@cards[:filler]) do
      post deck_cards_path, params: { deck_card: { deck_id: @deck.id, card_id: @cards[:filler].id, quantity: 1 } }
    end
  end

  test "SRC-26 refuses a quantity change and returns to the deck page" do
    assert_refused deck_path(@deck) do
      patch deck_card_path(@deck, line(:filler)), params: { deck_card: { quantity: 41 } }
    end
  end

  test "SRC-26 refuses a card removal and returns to the deck page" do
    extra = Card.create!(id: 100_903, kind: :library, name: "Strategy Extra", card_type: "Master", text: "")
    added = DeckCard.add(deck: @deck, card: extra, quantity: 1)

    assert_refused deck_path(@deck) do
      delete deck_card_path(@deck, added)
    end
  end

  test "SRC-26 refuses a text list import and returns to the deck page" do
    Card.where(id: bleed_deck_quantities.keys).update_all("name_search = unaccent(name)")

    assert_refused deck_path(@deck) do
      post confirm_deck_import_path(@deck), params: { text: "Crypt\n12x Strategy Vampire\nLibrary\n20x Strategy Bleed\n41x Strategy Filler" }
    end
  end

  test "SRC-26 refuses a TWDA deck copy and returns to the TWDA deck page" do
    twda = twda_deck

    assert_refused twda_deck_path(twda) do
      post twda_deck_copy_path(twda)
    end
  end

  test "SRC-26 refuses the deck classify button and keeps the previous classification" do
    assert_refused deck_path(@deck) do
      post classify_deck_strategy_path(@deck)
    end
  end

  test "SRC-26 refuses the TWDA deck classify button and keeps the previous classification" do
    twda = twda_deck
    twda.update_columns(auto_strategy_id: strategy("wall").id)
    users(:two).grant_role!("admin")
    sign_in_as users(:two)

    assert_refused twda_deck_path(twda) do
      post classify_twda_deck_strategy_path(twda)
    end
    assert_equal strategy("wall"), twda.reload.auto_strategy
  end

  private
    def line(key) = @deck.deck_cards.find_by!(card: @cards[key])

    def twda_deck
      event = Twda::Event.create!(name: "Timeout Open", date: "2021-12-19", identity_key: "timeout")
      deck = Twda::Deck.create!(external_id: "t1", name: "Sangria TWDA", player: "Arnau", event:)
      bleed_deck_quantities.each_with_index do |(card_id, count), position|
        card = Card.find(card_id)
        deck.deck_cards.create!(card:, external_card_id: card_id, kind: card.kind, count:, position:, printed_name: card.name)
      end
      deck
    end

    def stored
      [ Deck.order(:id).pluck(:id, :strategy_state, :auto_strategy_id, :updated_at),
        DeckCard.order(:id).pluck(:id, :deck_id, :card_id, :quantity),
        Deck::TwdaOrigin.count,
        Twda::Deck.order(:id).pluck(:id, :auto_strategy_id) ]
    end

    # The write runs with the bleed signal timing out: redirect with the error,
    # nothing stored changes and the signal name is logged.
    def assert_refused(target)
      before = stored
      log = StringIO.new
      logger = ActiveSupport::Logger.new(log)
      Rails.logger.broadcast_to(logger)

      with_timing_out_signals("bleed" => "+1 bleed") { yield }

      assert_redirected_to target
      assert_equal before, stored
      assert_includes log.string, "Bleed: bleed"
      follow_redirect!
      assert_select ".alert-danger", text: "Um sinal de estratégia excedeu o tempo limite. Nada foi alterado."
    ensure
      Rails.logger.stop_broadcasting_to(logger) if logger
    end
end
