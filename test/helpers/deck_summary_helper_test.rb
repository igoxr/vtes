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

  test "LAY-95 leading_bucket is the first bucket and never Sem disciplina" do
    assert_equal [ "Auspex", 3 ], leading_bucket({ none: 5, "Auspex" => 3 })
    assert_nil leading_bucket({ none: 5 })
    assert_nil leading_bucket({})
  end

  test "LAY-95 leading_text writes the name, the copies and the share, and nothing without a leader" do
    assert_equal "Combat 37 · 41,1%", leading_text({ "Combat" => 37, "Action" => 10 }, 90)
    assert_nil leading_text({ none: 4 }, 4)
  end

  test "LAY-95 group_range is one group, a range of the numbered ones, or nothing" do
    assert_equal "Grupo 3", group_range({ "3" => 2 })
    assert_equal "Grupos 3–4", group_range({ "4" => 5, "3" => 2, "ANY" => 1 })
    assert_nil group_range({ "ANY" => 1 })
    assert_nil group_range({})
  end

  test "LAY-96 distribution_note sums the copies of the rows over the total, past 100% when a card counts twice" do
    assert_equal "12 ocorrências · 150%", distribution_note({ "Action" => 8, "Combat" => 4 }, 8)
    assert_equal "1 ocorrência · 12,5%", distribution_note({ "Action" => 1 }, 8)
    assert_nil distribution_note({}, 8)
  end
end
