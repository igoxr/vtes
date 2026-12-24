require "test_helper"

class DeckSummaryHelperTest < ActionView::TestCase
  include CardsHelper

  test "LAY-83 distribution_rows keeps the order, takes the percentage of the section and may pass 100" do
    rows = distribution_rows("type", { "Action" => 5, "Combat" => 5 }, 5)

    assert_equal [ "Action", "Combat" ], rows.map(&:label)
    assert_equal [ 100.0, 100.0 ], rows.map(&:share)
    assert_equal [ "deck-type--action", "deck-type--combat" ], rows.map(&:tone)
  end

  test "LAY-83 distribution_rows gives clans, groups and disciplines a tone by position, starting over at the tenth" do
    rows = distribution_rows("clan", (1..10).to_h { [ "Clã #{_1}", 1 ] }, 10)

    assert_equal %w[deck-tone--1 deck-tone--2 deck-tone--3 deck-tone--4 deck-tone--5 deck-tone--6 deck-tone--7 deck-tone--8 deck-tone--9 deck-tone--1], rows.map(&:tone)
    assert_equal [ 10.0 ], rows.map(&:share).uniq
  end

  test "LAY-83 distribution_rows names the group and the missing discipline, the latter neutral and without an icon" do
    assert_equal [ "Grupo 3" ], distribution_rows("group", { "3" => 2 }, 2).map(&:label)

    row = distribution_rows("discipline", { none: 4 }, 4).sole
    assert_equal [ "Sem disciplina", "deck-tone--none", nil ], [ row.label, row.tone, row.icon ]
  end

  test "LAY-83 distribution_rows draws the glyph of a clan that has one and nothing for a clan without" do
    with, without = distribution_rows("clan", { "Ventrue" => 1, "Clan Without Glyph" => 1 }, 2)

    assert_includes with.icon, "icon--clan"
    assert_nil without.icon
  end
end
