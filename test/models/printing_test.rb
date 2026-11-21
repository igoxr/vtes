require "test_helper"

class PrintingTest < ActiveSupport::TestCase
  setup do
    @card = Card.create!(id: 100_001, kind: :library, name: "Abactor", card_type: "Action")
    @set = CardSet.create!(abbrev: "V5", vekn_id: 1, release_date: Date.new(2020, 11, 30))
  end

  test "rejects a duplicate card and set printing" do
    Printing.create!(card: @card, card_set: @set)
    assert_raises(ActiveRecord::RecordNotUnique) { Printing.create!(card: @card, card_set: @set) }
  end

  test "keeps several segments of one printing in order" do
    printing = Printing.create!(card: @card, card_set: @set)
    PrintingSegment.create!(printing: printing, position: 2, code: "PTr", quantity: "1")
    PrintingSegment.create!(printing: printing, position: 0, code: "PM", quantity: "2")
    PrintingSegment.create!(printing: printing, position: 1, code: "PN", quantity: "3")

    segments = Printing.find(printing.id).printing_segments
    assert_equal [ [ 0, "PM", "2" ], [ 1, "PN", "3" ], [ 2, "PTr", "1" ] ],
      segments.map { |segment| [ segment.position, segment.code, segment.quantity ] }
    assert_equal [ printing ], @card.printings.to_a
    assert_equal [ printing ], @set.printings.to_a
  end

  test "rejects two segments at the same position" do
    printing = Printing.create!(card: @card, card_set: @set)
    PrintingSegment.create!(printing: printing, position: 0, code: "PM")
    assert_raises(ActiveRecord::RecordNotUnique) { PrintingSegment.create!(printing: printing, position: 0, code: "PN") }
  end

  test "quantity accepts a half and nil" do
    printing = Printing.create!(card: @card, card_set: @set)
    half = PrintingSegment.create!(printing: printing, position: 0, code: "C", quantity: "½")
    none = PrintingSegment.create!(printing: printing, position: 1)

    assert_equal "½", half.reload.quantity
    assert_nil none.reload.quantity
    assert_equal "", none.code
  end

  test "precon? is false for rarity codes and an empty code" do
    %w[C U R V].push("").each do |code|
      assert_not PrintingSegment.new(code: code).precon?, code.inspect
    end
  end

  test "precon? is true for precon codes" do
    %w[PTo DoF].each do |code|
      assert PrintingSegment.new(code: code).precon?, code
    end
  end

  test "deleting a card removes its printings and segments and keeps the set" do
    printing = Printing.create!(card: @card, card_set: @set)
    PrintingSegment.create!(printing: printing, position: 0, code: "PM")

    @card.delete

    assert_equal 0, Printing.count
    assert_equal 0, PrintingSegment.count
    assert CardSet.exists?(@set.id)
  end
end
