require "test_helper"

class Deck::StatisticsTest < ActiveSupport::TestCase
  setup do
    @deck = Deck.create!(user: users(:one), name: "Deck A")
    @next_id = 300_000
  end

  def vampire(capacity:, group:, clans:)
    card = Card.create!(id: @next_id += 1, kind: :crypt, name: "Vampire #{@next_id}", card_type: "Vampire",
      capacity:, crypt_group: group)
    clans.each { card.card_clans.create!(clan: Clan.find_or_create_by!(name: _1)) }
    card
  end

  def library_card(types:, disciplines: [])
    card = Card.create!(id: @next_id += 1, kind: :library, name: "Library #{@next_id}", card_type: types.join("/"))
    types.each { card.card_card_types.create!(card_type: CardType.find_or_create_by!(name: _1)) }
    disciplines.each_with_index do |(abbrev, name), index|
      discipline = Discipline.find_or_create_by!(abbrev:, name:)
      card.card_discipline_requirements.create!(discipline:, group: index)
    end
    card
  end

  def put(card, quantity)
    @deck.deck_cards.create!(card:, quantity:)
  end

  def statistics
    Deck::Statistics.new(@deck.lines)
  end

  test "crypt totals and capacities weighted by copies (DECK-11)" do
    put vampire(capacity: 4, group: "4", clans: [ "Brujah" ]), 2
    put vampire(capacity: 10, group: "5", clans: [ "Ventrue" ]), 1

    crypt = statistics.crypt
    assert_equal 3, crypt.total
    assert_equal 4, crypt.capacity_min
    assert_equal 10, crypt.capacity_max
    assert_equal 6.0, crypt.capacity_average # (2 * 4 + 10) / 3
    assert_equal({ "4" => 2, "5" => 1 }, crypt.groups)
  end

  test "capacity average is rounded to 2 decimals (DECK-11)" do
    put vampire(capacity: 3, group: "4", clans: [ "Brujah" ]), 2
    put vampire(capacity: 10, group: "5", clans: [ "Ventrue" ]), 1

    assert_equal 5.33, statistics.crypt.capacity_average # (2 * 3 + 10) / 3 = 5.333...
  end

  test "clans count copies and a two-clan card counts in both (DECK-11)" do
    put vampire(capacity: 5, group: "3", clans: [ "Toreador" ]), 3
    put vampire(capacity: 6, group: "3", clans: %w[Brujah Toreador]), 2

    assert_equal({ "Toreador" => 5, "Brujah" => 2 }, statistics.crypt.clans)
  end

  test "ANY is its own crypt group key (DECK-11)" do
    put vampire(capacity: 3, group: "ANY", clans: [ "Caitiff" ]), 1
    put vampire(capacity: 4, group: "2", clans: [ "Caitiff" ]), 1

    assert_equal({ "2" => 1, "ANY" => 1 }, statistics.crypt.groups)
  end

  test "an empty crypt has total 0 and no capacities (DECK-11)" do
    put library_card(types: [ "Master" ]), 1

    crypt = statistics.crypt
    assert_equal 0, crypt.total
    assert_nil crypt.capacity_min
    assert_nil crypt.capacity_max
    assert_nil crypt.capacity_average
    assert_equal({}, crypt.clans)
    assert_equal({}, crypt.groups)
  end

  test "library totals by copies and multi-type cards count in each type (DECK-12)" do
    put library_card(types: [ "Action Modifier", "Reaction" ]), 3
    put library_card(types: [ "Master" ]), 4
    put vampire(capacity: 5, group: "3", clans: [ "Brujah" ]), 12

    library = statistics.library
    assert_equal 7, library.total
    assert_equal({ "Master" => 4, "Action Modifier" => 3, "Reaction" => 3 }, library.types)
  end

  test "required disciplines count in each one and cards without requirement go to :none (DECK-12)" do
    put library_card(types: [ "Action" ], disciplines: [ %w[dom Dominate], %w[pre Presence] ]), 2
    put library_card(types: [ "Action" ], disciplines: [ %w[dom Dominate] ]), 1
    put library_card(types: [ "Master" ]), 5

    assert_equal({ none: 5, "Dominate" => 3, "Presence" => 2 }, statistics.library.disciplines)
  end

  test "an empty library has total 0 and empty maps (DECK-12)" do
    put vampire(capacity: 5, group: "3", clans: [ "Brujah" ]), 1

    library = statistics.library
    assert_equal 0, library.total
    assert_equal({}, library.types)
    assert_equal({}, library.disciplines)
  end

  test "buckets are sorted by count desc, then name" do
    put vampire(capacity: 5, group: "3", clans: [ "Ventrue" ]), 2
    put vampire(capacity: 5, group: "3", clans: [ "Brujah" ]), 2
    put vampire(capacity: 5, group: "4", clans: [ "Malkavian" ]), 3

    assert_equal %w[Malkavian Brujah Ventrue], statistics.crypt.clans.keys
    assert_equal %w[3 4], statistics.crypt.groups.keys
  end

  test "reads preloaded deck lines without further queries" do
    put vampire(capacity: 5, group: "3", clans: [ "Brujah" ]), 1
    put library_card(types: [ "Action" ], disciplines: [ %w[dom Dominate] ]), 1
    lines = @deck.lines.load

    assert_queries_count(0) do
      stats = Deck::Statistics.new(lines)
      stats.crypt
      stats.library
    end
  end
end
