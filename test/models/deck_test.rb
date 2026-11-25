require "test_helper"

class DeckTest < ActiveSupport::TestCase
  setup do
    @user = users(:one)
    @other = users(:two)
  end

  # A failed statement aborts the test transaction; a savepoint keeps it usable.
  def assert_db_raises(error, &block)
    assert_raises(error) { Deck.transaction(requires_new: true, &block) }
  end

  def build(**attrs)
    Deck.new({ user: @user, name: "Camarilla Tremere" }.merge(attrs))
  end

  test "accepts names of 1 and 100 characters" do
    assert build(name: "a").valid?
    assert build(name: "a" * 100).valid?
    assert_equal 1..100, Deck::NAME_LENGTH
  end

  test "rejects a blank, too long or multi-line name" do
    [ nil, "", "   ", "a" * 101, "two\nlines", "two\rlines", "line\r\nbreak" ].each do |name|
      deck = build(name: name)
      assert_not deck.valid?, "expected #{name.inspect} to be rejected"
      assert deck.errors[:name].any?, "no name error for #{name.inspect}"
    end
  end

  test "requires a user" do
    deck = build(user: nil)
    assert_not deck.valid?
    assert deck.errors.of_kind?(:user, :blank)
  end

  test "a new deck is private" do
    assert_equal false, Deck.new.public
    assert_equal false, Deck.create!(user: @user, name: "New").reload.public
  end

  test "the database rejects a name outside 1..100 characters" do
    deck = Deck.create!(user: @user, name: "Valid")

    assert_db_raises(ActiveRecord::StatementInvalid) { deck.update_column(:name, "") }
    assert_db_raises(ActiveRecord::StatementInvalid) { deck.update_column(:name, "a" * 101) }
    assert_db_raises(ActiveRecord::StatementInvalid) do
      Deck.insert_all([ { user_id: @user.id, name: "", created_at: Time.current, updated_at: Time.current } ])
    end
    assert_equal "Valid", deck.reload.name
  end

  test "deleting the user deletes their decks only" do
    mine = Deck.create!(user: @user, name: "Mine")
    theirs = Deck.create!(user: @other, name: "Theirs")

    @user.destroy!

    assert_not Deck.exists?(mine.id)
    assert Deck.exists?(theirs.id)
  end

  test "the database deletes decks with their user" do
    Deck.create!(user: @user, name: "Mine")
    keep = Deck.create!(user: @other, name: "Theirs")

    User.where(id: @user.id).delete_all

    assert_equal [ keep.id ], Deck.pluck(:id)
  end

  test "visible_to a visitor returns only public decks" do
    pub = Deck.create!(user: @user, name: "Public", public: true)
    Deck.create!(user: @user, name: "Private")

    assert_equal [ pub ], Deck.visible_to(nil).to_a
  end

  test "visible_to the owner returns their private decks and every public one" do
    private_deck = Deck.create!(user: @user, name: "Private")
    own_public = Deck.create!(user: @user, name: "Own public", public: true)
    other_public = Deck.create!(user: @other, name: "Other public", public: true)
    Deck.create!(user: @other, name: "Other private")

    assert_equal [ private_deck, own_public, other_public ].map(&:id).sort, Deck.visible_to(@user).ids.sort
  end

  test "visible_to another user excludes the owner's private deck" do
    Deck.create!(user: @user, name: "Private")
    pub = Deck.create!(user: @user, name: "Public", public: true)
    mine = Deck.create!(user: @other, name: "Mine")

    assert_equal [ pub.id, mine.id ].sort, Deck.visible_to(@other).ids.sort
  end

  test "to_param is the id and the parameterized name" do
    deck = Deck.create!(user: @user, name: "Camarilla Tremere!")

    assert_equal "#{deck.id}-camarilla-tremere", deck.to_param
    assert_equal deck, Deck.find(deck.to_param)
  end

  test "replace_lines! replaces the lines and touches the deck, nothing else (DECK-17)" do
    doll = Card.create!(id: 100_001, kind: :library, name: "Blood Doll", card_type: "Master")
    abactor = Card.create!(id: 100_002, kind: :library, name: "Abactor", card_type: "Action")
    vampire = Card.create!(id: 200_001, kind: :crypt, name: "Alan Sovereign", card_type: "Vampire", crypt_group: "3")
    deck = Deck.create!(user: @user, name: "Target")
    other = Deck.create!(user: @user, name: "Other")
    deck.deck_cards.create!(card: doll, quantity: 7)
    deck.deck_cards.create!(card: abactor, quantity: 1)
    other.deck_cards.create!(card: doll, quantity: 3)
    set = CardSet.create!(abbrev: "V5", vekn_id: 1, release_date: Date.new(2020, 11, 30))
    item = CollectionItem.create!(user: @user, printing: Printing.create!(card: doll, card_set: set), quantity: 2)
    deck.update_column(:updated_at, 1.day.ago)

    deck.replace_lines!(vampire.id => 12, doll.id => 60)

    assert_equal [ [ doll.id, 60 ], [ vampire.id, 12 ] ], deck.deck_cards.order(:card_id).pluck(:card_id, :quantity)
    assert_equal [ [ doll.id, 3 ] ], other.deck_cards.pluck(:card_id, :quantity)
    assert_equal 2, item.reload.quantity
    assert_in_delta Time.current, deck.reload.updated_at, 5

    deck.replace_lines!({})
    assert_empty deck.deck_cards
  end

  test "replace_lines! with an invalid quantity raises and keeps the old lines (DECK-15)" do
    doll = Card.create!(id: 100_001, kind: :library, name: "Blood Doll", card_type: "Master")
    abactor = Card.create!(id: 100_002, kind: :library, name: "Abactor", card_type: "Action")
    deck = Deck.create!(user: @user, name: "Target")
    deck.deck_cards.create!(card: doll, quantity: 7)

    # No outer savepoint: only replace_lines!'s own transaction can keep the old lines.
    assert_raises(ActiveRecord::StatementInvalid) { deck.replace_lines!(abactor.id => 5, doll.id => 0) }
    assert_raises(ActiveRecord::StatementInvalid) { deck.replace_lines!(abactor.id => 1000) }

    assert_equal [ [ doll.id, 7 ] ], deck.deck_cards.reload.pluck(:card_id, :quantity)
  end

  test "replace_lines! locks the deck row inside its own transaction (DECK-17)" do
    deck = Deck.create!(user: @user, name: "Target")
    baseline = Deck.connection.open_transactions
    depths = []
    deck.define_singleton_method(:lock!) { |*args| depths << Deck.connection.open_transactions; super(*args) }

    deck.replace_lines!({})

    assert_equal [ baseline + 1 ], depths
  end
end
