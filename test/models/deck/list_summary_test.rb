require "test_helper"

class Deck::ListSummaryTest < ActiveSupport::TestCase
  setup do
    @next_id = 900_000
    @clans = %w[Brujah Toreador].index_with { Clan.find_or_create_by!(name: _1) }
    @disciplines = { "aus" => "Auspex", "cel" => "Celerity", "pot" => "Potence", "pre" => "Presence" }
      .to_h { |abbrev, name| [ abbrev, Discipline.find_or_create_by!(abbrev:) { _1.name = name } ] }
  end

  def entry(name, quantity, kind: "crypt", types: [ "Vampire" ], capacity: nil, group: nil, clans: [], disciplines: [], resolved: true)
    if resolved
      card = Card.create!(id: @next_id += 1, kind:, name:, card_type: types.join("/"), capacity:, crypt_group: group)
      clans.each { card.clans << @clans.fetch(_1) }
      disciplines.each { card.card_disciplines.create!(discipline: @disciplines.fetch(_1), level: "inferior") }
    end

    Deck::ListEntry.new(kind:, quantity:, card:, name:, types:, comment: nil)
  end

  test "LAY-22 the crypt summary counts every copy and reads capacity, groups, clans and disciplines from the records" do
    summary = Deck::ListSummary.new([
      entry("Ana", 3, capacity: 5, group: "3", clans: [ "Brujah" ], disciplines: %w[pot pre]),
      entry("Bia", 1, capacity: 8, group: "2", clans: [ "Toreador" ], disciplines: %w[cel aus]),
      entry("Caio", 2, capacity: 3, group: "2", clans: [ "Toreador" ], disciplines: %w[cel]),
      entry("Fantasma", 1, resolved: false)
    ])

    crypt = summary.crypt

    assert_equal [ 7, 4, 57.1 ], [ crypt.total, crypt.unique, crypt.unique_share ]
    assert_equal [ 3, 8, 4.83 ], [ crypt.capacity_min, crypt.capacity_max, crypt.capacity_average ]
    assert_equal %w[2 3], crypt.groups
    assert_equal %w[Brujah Toreador], crypt.clans
    # cel, pot and pre have three copies each: the tie breaks by abbreviation, and aus (1) is left out.
    assert_equal %w[cel pot pre], crypt.base_disciplines.map(&:abbrev)
  end

  test "LAY-22 the filter matches names without accent or case, and the type narrows the library only" do
    summary = Deck::ListSummary.new([
      entry("Inês Vrána", 1),
      entry("Bia", 1),
      entry("Ação Ínclita", 2, kind: "library", types: [ "Action" ]),
      entry("Murro", 1, kind: "library", types: [ "Combat" ]),
      entry("Ines perdida", 1, kind: "library", types: [ "Master" ], resolved: false)
    ])
    names = ->(**criteria) { summary.filter(**criteria).transform_values { |lines| lines.map(&:name) } }

    assert_equal({ "crypt" => [ "Inês Vrána" ], "library" => [ "Ines perdida" ] }, names.(q: "INES"))
    assert_equal({ "crypt" => [], "library" => [ "Murro" ] }, names.(q: "comb"))
    assert_equal({ "crypt" => [ "Inês Vrána", "Bia" ], "library" => [ "Ação Ínclita" ] }, names.(type: "Action"))
    assert_equal 2, summary.filter(q: "nada").size
    assert_equal({ "crypt" => [], "library" => [] }, names.(q: "nada"))
  end
end
