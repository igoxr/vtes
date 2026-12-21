require "test_helper"

class CollectionItemTest < ActiveSupport::TestCase
  setup do
    @user = users(:one)
    @other = users(:two)
    card = Card.create!(id: 100_001, kind: :library, name: "Abactor", card_type: "Action")
    set = CardSet.create!(abbrev: "V5", vekn_id: 1, release_date: Date.new(2020, 11, 30))
    @printing = Printing.create!(card: card, card_set: set)
  end

  # A failed statement aborts the test transaction; a savepoint keeps it usable.
  def assert_db_raises(error, &block)
    assert_raises(error) { CollectionItem.transaction(requires_new: true, &block) }
  end

  def build(**attrs)
    CollectionItem.new({ user: @user, printing: @printing, quantity: 1 }.merge(attrs))
  end

  test "accepts the quantity limits" do
    assert build(quantity: 1).valid?
    assert build(quantity: 9_999).valid?
  end

  test "rejects a quantity out of range or not an integer" do
    [ 0, 10_000, -1, "1.5", "abc", nil ].each do |quantity|
      item = build(quantity: quantity)
      assert_not item.valid?, "expected #{quantity.inspect} to be rejected"
      assert item.errors[:quantity].any?, "no quantity error for #{quantity.inspect}"
    end
  end

  test "accepts each condition and the empty one" do
    ([ "" ] + CollectionItem::CONDITIONS).each { |condition| assert build(condition: condition).valid?, condition }
    assert_equal %w[near_mint lightly_played moderately_played heavily_played damaged], CollectionItem::CONDITIONS
    assert_not build(condition: "mint").valid?
  end

  test "accepts each language and the empty one" do
    ([ "" ] + CollectionItem::LANGUAGES).each { |language| assert build(language: language).valid?, language }
    assert_equal %w[en pt es fr de it], CollectionItem::LANGUAGES
    assert_not build(language: "ja").valid?
  end

  test "requires a printing" do
    item = build(printing: nil)
    assert_not item.valid?
    assert item.errors.of_kind?(:printing, :blank)
  end

  test "defaults condition and language to empty" do
    item = CollectionItem.create!(user: @user, printing: @printing, quantity: 2)
    assert_equal "", item.reload.condition
    assert_equal "", item.language
  end

  test "rejects a duplicate key with a pt-BR message" do
    CollectionItem.create!(user: @user, printing: @printing, quantity: 1)
    duplicate = build
    assert_not duplicate.valid?
    assert_includes duplicate.errors.full_messages, "Impressão já está na coleção com essa condição e idioma"
  end

  test "database check constraints back the validations" do
    row = { user_id: @user.id, printing_id: @printing.id, quantity: 1, condition: "", language: "", created_at: Time.current, updated_at: Time.current }
    assert_db_raises(ActiveRecord::StatementInvalid) { CollectionItem.insert_all!([ row.merge(quantity: 0) ]) }
    assert_db_raises(ActiveRecord::StatementInvalid) { CollectionItem.insert_all!([ row.merge(quantity: 10_000) ]) }
    assert_db_raises(ActiveRecord::StatementInvalid) { CollectionItem.insert_all!([ row.merge(condition: "mint") ]) }
    assert_db_raises(ActiveRecord::StatementInvalid) { CollectionItem.insert_all!([ row.merge(language: "ja") ]) }

    item = CollectionItem.create!(user: @user, printing: @printing, quantity: 1)
    assert_db_raises(ActiveRecord::StatementInvalid) { item.update_column(:quantity, 0) }
    assert_db_raises(ActiveRecord::StatementInvalid) { item.update_column(:language, "ja") }
  end

  test "database unique key rejects the same key twice, including empty condition and language" do
    row = { user_id: @user.id, printing_id: @printing.id, quantity: 1, condition: "", language: "", created_at: Time.current, updated_at: Time.current }
    CollectionItem.insert_all!([ row ])
    assert_db_raises(ActiveRecord::RecordNotUnique) { CollectionItem.insert_all!([ row ]) }
  end

  test "two users may hold the same key" do
    CollectionItem.create!(user: @user, printing: @printing, quantity: 1)
    assert_difference -> { CollectionItem.count }, 1 do
      CollectionItem.create!(user: @other, printing: @printing, quantity: 1)
    end
  end

  test "deleting a referenced printing is blocked" do
    CollectionItem.create!(user: @user, printing: @printing, quantity: 1)
    assert_db_raises(ActiveRecord::InvalidForeignKey) { Printing.where(id: @printing.id).delete_all }
    assert Printing.exists?(@printing.id)
  end

  test "deleting a user deletes only their items" do
    mine = CollectionItem.create!(user: @user, printing: @printing, quantity: 1)
    theirs = CollectionItem.create!(user: @other, printing: @printing, quantity: 1)
    @user.destroy!
    assert_not CollectionItem.exists?(mine.id)
    assert CollectionItem.exists?(theirs.id)
  end

  test "deleting a user at the database level cascades" do
    CollectionItem.create!(user: @user, printing: @printing, quantity: 1)
    User.where(id: @user.id).delete_all
    assert_equal 0, CollectionItem.where(user_id: @user.id).count
  end

  test "add creates a new key" do
    item = CollectionItem.add(user: @user, printing: @printing, quantity: 3, condition: "near_mint", language: "pt")
    assert item.persisted?
    assert_equal [ 3, "near_mint", "pt" ], [ item.quantity, item.condition, item.language ]
  end

  test "add increments an existing key" do
    CollectionItem.add(user: @user, printing: @printing, quantity: 3, condition: "near_mint", language: "pt")
    item = CollectionItem.add(user: @user, printing: @printing, quantity: "2", condition: "near_mint", language: "pt")
    assert item.persisted?
    assert_equal 5, item.quantity
    assert_equal 1, @user.collection_items.count
  end

  test "add with another condition creates a second item" do
    CollectionItem.add(user: @user, printing: @printing, quantity: 1, condition: "near_mint")
    CollectionItem.add(user: @user, printing: @printing, quantity: 1, condition: "damaged")
    assert_equal 2, @user.collection_items.count
  end

  test "add rejects a sum past 9999 and keeps the stored quantity" do
    CollectionItem.add(user: @user, printing: @printing, quantity: 9_998)
    item = CollectionItem.add(user: @user, printing: @printing, quantity: 2)
    assert item.errors.any?
    assert_equal 9_998, CollectionItem.find_by!(user: @user, printing: @printing).quantity
  end

  test "add accepts a sum of exactly 9999" do
    CollectionItem.add(user: @user, printing: @printing, quantity: 9_998)
    item = CollectionItem.add(user: @user, printing: @printing, quantity: 1)
    assert item.errors.empty?
    assert_equal 9_999, item.reload.quantity
  end

  test "add rejects invalid quantities without touching an existing item" do
    CollectionItem.add(user: @user, printing: @printing, quantity: 5)
    [ 0, -1, "1.5", "abc", nil, 10_000 ].each do |quantity|
      item = CollectionItem.add(user: @user, printing: @printing, quantity: quantity)
      assert item.errors.any?, "expected #{quantity.inspect} to be rejected"
      assert_equal 5, CollectionItem.find_by!(user: @user, printing: @printing).quantity
    end
  end

  test "add rejects an invalid quantity for a new key and creates nothing" do
    assert_no_difference -> { CollectionItem.count } do
      item = CollectionItem.add(user: @user, printing: @printing, quantity: "1.5")
      assert item.errors.any?
    end
  end

  # Simulates a concurrent request: the rival row lands after this one's
  # validations passed, so only the unique index can still reject the write.
  def with_rival_item(**attrs)
    rival = proc { CollectionItem.insert_all!([ attrs.merge(quantity: 1) ]) }
    CollectionItem.after_validation(rival)
    yield
  ensure
    CollectionItem.skip_callback(:validation, :after, rival)
  end

  test "add that loses a race on the unique key returns the taken error instead of raising" do
    item = nil
    with_rival_item(user_id: @user.id, printing_id: @printing.id, condition: "", language: "") do
      item = CollectionItem.add(user: @user, printing: @printing, quantity: "2")
    end

    assert_equal [ "já está na coleção com essa condição e idioma" ], item.errors.messages_for(:printing_id)
    assert_not item.persisted?
    assert_equal 0, CollectionItem.where(user: @user).count
  end

  test "an update that loses a race on the unique key is a taken error and keeps the stored values" do
    item = CollectionItem.create!(user: @user, printing: @printing, quantity: 3, condition: "damaged")

    with_rival_item(user_id: @user.id, printing_id: @printing.id, condition: "near_mint", language: "") do
      assert_not item.update(condition: "near_mint")
    end

    assert item.errors.of_kind?(:printing_id, :taken)
    assert_equal [ [ "damaged", 3 ] ], CollectionItem.where(user: @user).pluck(:condition, :quantity)
  end

  test "LAY-37 step_quantity writes only inside 1..9999 and leaves the record otherwise" do
    card = Card.create!(id: 100_777, kind: :library, name: "Stepper", card_type: "Action")
    printing = Printing.create!(card:, card_set: CardSet.create!(abbrev: "STP", vekn_id: 77))
    item = CollectionItem.create!(user: users(:one), printing:, quantity: 1)

    assert_not item.step_quantity(-1)
    assert_equal 1, item.reload.quantity
    assert item.step_quantity(1)
    assert_equal 2, item.reload.quantity

    item.update!(quantity: 9999)
    assert_not item.step_quantity(1)
    assert_equal 9999, item.reload.quantity
  end
end
