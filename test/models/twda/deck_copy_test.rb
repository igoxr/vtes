require "test_helper"

class Twda::DeckCopyTest < ActiveSupport::TestCase
  TWDA_TABLES = %w[twda_events twda_decks twda_deck_cards].freeze

  setup do
    @user = users(:one)
    @vampire = Card.create!(id: 201393, kind: "crypt", name: "Tupdog", card_type: "Vampire")
    @magnum = Card.create!(id: 100001, kind: "library", name: ".44 Magnum", card_type: "Equipment")
    event = Twda::Event.create!(name: "La Marató 2021", date: "2021-12-19", identity_key: "marato")
    @twda = Twda::Deck.create!(external_id: "10009", name: "4 Tupdog", player: "Arnau Diez Sans", event:)
  end

  def add_line(external_card_id, count, card_id: external_card_id, printed_name: "Card #{external_card_id}", kind: "crypt")
    @twda.deck_cards.create!(external_card_id:, card_id:, count:, kind:, printed_name:, position: @twda.deck_cards.count)
  end

  def twda_snapshot
    TWDA_TABLES.index_with { |table| ActiveRecord::Base.connection.select_rows("SELECT * FROM #{table} ORDER BY id") }
  end

  def copy = Twda::DeckCopy.new(@twda.reload)

  # --- TWDA-22 ---------------------------------------------------------------

  test "creates a private deck of the user with one line per resolved card and the source quantities (TWDA-22)" do
    add_line(201393, 24)
    add_line(100001, 4, kind: "library")
    other = @user.decks.create!(name: "Existing")
    other.replace_lines!(@vampire.id => 2)
    before = twda_snapshot

    deck = copy.create!(@user)

    assert_instance_of ::Deck, deck
    assert deck.persisted?
    assert_equal [ @user.id, false, "4 Tupdog" ], [ deck.user_id, deck.public, deck.name ]
    assert_equal({ 201393 => 24, 100001 => 4 }, deck.deck_cards.pluck(:card_id, :quantity).to_h)
    assert_equal before, twda_snapshot
    assert_equal({ 201393 => 2 }, other.reload.deck_cards.pluck(:card_id, :quantity).to_h)
    assert_equal "Existing", other.name
  end

  # --- TWDA-23 ---------------------------------------------------------------

  test "unresolved lines stay out of the copy and are listed as omitted with label, ID and count (TWDA-23)" do
    add_line(201393, 24)
    add_line(201222, 1, card_id: nil, printed_name: "Saiz")
    add_line(100984, 2, card_id: nil, printed_name: "Information Highway", kind: "library")

    result = copy

    assert_equal({ 201393 => 24 }, result.quantities)
    assert_equal [ [ "Saiz", 201222, 1 ], [ "Information Highway", 100984, 2 ] ],
                 result.omitted_lines.map { [ _1.printed_name, _1.external_card_id, _1.count ] }
    assert_equal({ 201393 => 24 }, result.create!(@user).deck_cards.pluck(:card_id, :quantity).to_h)
  end

  test "with no resolved line nothing can be copied and no deck is created (TWDA-23 edge)" do
    add_line(201222, 1, card_id: nil)

    result = copy

    assert_not result.copyable?
    assert_no_difference -> { ::Deck.count } do
      assert_nil result.create!(@user)
    end
    assert_equal 1, result.omitted_lines.size
  end

  # --- name ------------------------------------------------------------------

  test "an empty source name uses the displayed pt-BR name (D1, TWDA-22)" do
    @twda.update!(name: "")
    add_line(201393, 12)

    deck = copy.create!(@user)

    assert_equal "Deck sem nome de Arnau Diez Sans", deck.name
  end

  test "a long or multi-line source name fits the deck name rule (TWDA-22)" do
    @twda.update!(name: "x" * 120)
    assert_equal 100, copy.name.size
    assert_predicate @user.decks.build(name: copy.name), :valid?

    @twda.update!(name: "Line one\r\nLine two")
    assert_equal "Line one Line two", copy.name
    assert_predicate @user.decks.build(name: copy.name), :valid?
  end

  # --- atomicity ---------------------------------------------------------------

  test "a failure while writing the lines leaves no empty deck behind (TWDA-22)" do
    add_line(201393, 24)
    result = copy
    result.define_singleton_method(:quantities) { { 999_999 => 1 } } # a card that no longer exists

    assert_no_difference -> { ::Deck.count } do
      assert_raises(ActiveRecord::InvalidForeignKey) { result.create!(@user) }
    end
  end
end
