require "test_helper"

class DeckCardTest < ActiveSupport::TestCase
  setup do
    @user = users(:one)
    @deck = Deck.create!(user: @user, name: "Deck A")
    @other_deck = Deck.create!(user: users(:two), name: "Deck B")
    @crypt = Card.create!(id: 200_001, kind: :crypt, name: "Alan Sovereign", card_type: "Vampire")
    @library = Card.create!(id: 100_001, kind: :library, name: "Abactor", card_type: "Action")
  end

  # A failed statement aborts the test transaction; a savepoint keeps it usable.
  def assert_db_raises(error, &block)
    assert_raises(error) { DeckCard.transaction(requires_new: true, &block) }
  end

  def build(**attrs)
    DeckCard.new({ deck: @deck, card: @library, quantity: 1 }.merge(attrs))
  end

  def row(deck: @deck, card: @library, quantity: 1)
    { deck_id: deck.id, card_id: card.id, quantity:, created_at: Time.current, updated_at: Time.current }
  end

  test "accepts the quantity limits" do
    assert build(quantity: 1).valid?
    assert build(quantity: 999).valid?
    assert_equal 1..999, DeckCard::QUANTITY_RANGE
  end

  test "rejects a quantity out of range or not an integer" do
    [ 0, 1_000, -1, "1.5", "abc", nil ].each do |quantity|
      line = build(quantity: quantity)
      assert_not line.valid?, "expected #{quantity.inspect} to be rejected"
      assert line.errors[:quantity].any?, "no quantity error for #{quantity.inspect}"
    end
  end

  test "requires a card and a deck" do
    line = build(card: nil)
    assert_not line.valid?
    assert line.errors.of_kind?(:card, :blank)

    line = build(deck: nil)
    assert_not line.valid?
    assert line.errors.of_kind?(:deck, :blank)
  end

  test "section is crypt for a crypt card and library for a library card" do
    assert_equal "crypt", build(card: @crypt).section
    assert_equal "library", build(card: @library).section
  end

  test "a second line of the same card in the deck is a validation error with a pt-BR message" do
    DeckCard.create!(deck: @deck, card: @library, quantity: 1)
    line = build

    assert_not line.valid?
    assert_includes line.errors.full_messages, "Carta já está no deck"
  end

  test "save reports a race on the unique index as the same validation error" do
    DeckCard.create!(deck: @deck, card: @library, quantity: 1)
    line = build
    line.define_singleton_method(:valid?) { |*| true }

    assert_not line.save
    assert line.errors.of_kind?(:card_id, :taken)
  end

  test "the database rejects a quantity out of range" do
    line = DeckCard.create!(deck: @deck, card: @library, quantity: 1)

    assert_db_raises(ActiveRecord::StatementInvalid) { line.update_column(:quantity, 0) }
    assert_db_raises(ActiveRecord::StatementInvalid) { line.update_column(:quantity, 1_000) }
    assert_equal 1, line.reload.quantity
  end

  test "the database rejects the same card twice in a deck" do
    DeckCard.insert_all!([ row ])

    assert_db_raises(ActiveRecord::RecordNotUnique) { DeckCard.insert_all!([ row ]) }
  end

  test "the same card may be in two decks" do
    DeckCard.create!(deck: @deck, card: @library, quantity: 1)

    assert_difference -> { DeckCard.count }, 1 do
      DeckCard.create!(deck: @other_deck, card: @library, quantity: 1)
    end
  end

  test "deleting a card held by a line raises a foreign key error" do
    DeckCard.create!(deck: @deck, card: @library, quantity: 1)

    assert_db_raises(ActiveRecord::InvalidForeignKey) { Card.where(id: @library.id).delete_all }
    assert Card.exists?(@library.id)
  end

  test "destroying a deck deletes its lines only and leaves collections intact" do
    set = CardSet.create!(abbrev: "V5", vekn_id: 1, release_date: Date.new(2020, 11, 30))
    printing = Printing.create!(card: @library, card_set: set)
    CollectionItem.create!(user: @user, printing: printing, quantity: 3)
    DeckCard.create!(deck: @deck, card: @library, quantity: 2)
    DeckCard.create!(deck: @deck, card: @crypt, quantity: 1)
    kept = DeckCard.create!(deck: @other_deck, card: @library, quantity: 4)

    @deck.destroy!

    assert_equal [ kept.id ], DeckCard.pluck(:id)
    assert_equal [ [ printing.id, 3 ] ], CollectionItem.pluck(:printing_id, :quantity)
  end

  test "the database deletes lines with their deck" do
    DeckCard.create!(deck: @deck, card: @library, quantity: 2)
    kept = DeckCard.create!(deck: @other_deck, card: @library, quantity: 1)

    Deck.where(id: @deck.id).delete_all

    assert_equal [ kept.id ], DeckCard.pluck(:id)
  end

  test "add creates a line for a new card" do
    line = DeckCard.add(deck: @deck, card: @library, quantity: 3)

    assert line.persisted?
    assert_equal 3, line.reload.quantity
    assert_equal [ @library.id ], @deck.deck_cards.pluck(:card_id)
  end

  test "add locks the deck row inside a transaction" do
    baseline = DeckCard.connection.open_transactions
    depths = []
    @deck.define_singleton_method(:lock!) { |*args| depths << DeckCard.connection.open_transactions; super(*args) }

    DeckCard.add(deck: @deck, card: @library, quantity: 1)

    assert_equal [ baseline + 1 ], depths
  end

  test "add increments an existing line" do
    DeckCard.add(deck: @deck, card: @library, quantity: 3)
    line = DeckCard.add(deck: @deck, card: @library, quantity: "2")

    assert line.persisted?
    assert_equal 5, line.reload.quantity
    assert_equal 1, @deck.deck_cards.count
  end

  test "add accepts a sum of exactly 999" do
    DeckCard.add(deck: @deck, card: @library, quantity: 998)

    assert_equal 999, DeckCard.add(deck: @deck, card: @library, quantity: 1).reload.quantity
  end

  test "add rejects a sum past 999 and keeps the stored quantity" do
    DeckCard.add(deck: @deck, card: @library, quantity: 998)
    line = DeckCard.add(deck: @deck, card: @library, quantity: 2)

    assert line.errors[:quantity].any?
    assert_equal 998, DeckCard.find_by!(deck: @deck, card: @library).quantity
  end

  test "add rejects an invalid quantity for a new or an existing line" do
    [ 0, 1_000, "1.5", "abc", nil ].each do |quantity|
      line = DeckCard.add(deck: @deck, card: @library, quantity: quantity)
      assert_not line.persisted?, quantity.inspect
      assert line.errors[:quantity].any?, quantity.inspect
    end

    DeckCard.add(deck: @deck, card: @library, quantity: 2)
    line = DeckCard.add(deck: @deck, card: @library, quantity: 0)
    assert line.errors[:quantity].any?
    assert_equal 2, DeckCard.find_by!(deck: @deck, card: @library).quantity
  end

  test "adding to deck A never changes deck B" do
    DeckCard.add(deck: @other_deck, card: @library, quantity: 5)

    DeckCard.add(deck: @deck, card: @library, quantity: 2)

    assert_equal 5, DeckCard.find_by!(deck: @other_deck, card: @library).quantity
    assert_equal 2, DeckCard.find_by!(deck: @deck, card: @library).quantity
  end

  test "add moves the deck's updated_at" do
    @deck.update_column(:updated_at, 1.day.ago)
    before = @deck.reload.updated_at

    DeckCard.add(deck: @deck, card: @library, quantity: 1)

    assert_operator @deck.reload.updated_at, :>, before
  end

  test "lines preloads the card relations without per-line queries" do
    DeckCard.create!(deck: @deck, card: @library, quantity: 1)
    DeckCard.create!(deck: @deck, card: @crypt, quantity: 1)

    lines = @deck.lines.to_a
    queries = 0
    counter = ->(*, payload) { queries += 1 unless payload[:name] == "SCHEMA" }
    ActiveSupport::Notifications.subscribed(counter, "sql.active_record") do
      lines.each { |line| [ line.card.clans.to_a, line.card.card_types.to_a, line.card.card_discipline_requirements.map(&:discipline) ] }
    end

    assert_equal 2, lines.size
    assert_equal 0, queries
  end
end
