require "test_helper"

class Collection::SummaryTest < ActiveSupport::TestCase
  setup do
    @user = users(:one)
    @v5 = CardSet.create!(abbrev: "V5", vekn_id: 1, release_date: Date.new(2020, 11, 30))
    @kot = CardSet.create!(abbrev: "KoT", vekn_id: 2, release_date: Date.new(2002, 1, 1))
    @abactor = Card.create!(id: 100_001, kind: :library, name: "Abactor", card_type: "Action")
    @anson = Card.create!(id: 200_001, kind: :crypt, name: "Anson", card_type: "Vampire", crypt_group: "3")
  end

  def add(user, card, set, quantity, **attributes)
    CollectionItem.create!(user:, printing: Printing.find_or_create_by!(card:, card_set: set), quantity:, **attributes)
  end

  test "LAY-40 sums copies, splits crypt and library with percentages and counts sets and unique cards" do
    add(@user, @anson, @v5, 3)
    add(@user, @abactor, @v5, 10)
    add(@user, @abactor, @kot, 4)
    add(@user, @abactor, @kot, 1, condition: "damaged")
    add(users(:two), @anson, @kot, 50)

    summary = Collection::Summary.new(@user)

    assert_equal 18, summary.total_copies
    assert_equal 3, summary.crypt_copies
    assert_equal 15, summary.library_copies
    assert_equal 17, summary.crypt_share
    assert_equal 83, summary.library_share
    assert_equal 2, summary.unique_cards
    assert_equal %w[KoT V5], summary.sets
  end

  test "LAY-40 an empty collection has zero totals and no share" do
    summary = Collection::Summary.new(@user)

    assert_equal 0, summary.total_copies
    assert_equal 0, summary.crypt_share
    assert_equal 0, summary.library_share
    assert_equal 0, summary.unique_cards
    assert_equal [], summary.sets
  end
end
