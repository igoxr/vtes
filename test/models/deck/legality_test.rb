require "test_helper"

class Deck::LegalityTest < ActiveSupport::TestCase
  Line = Data.define(:card, :quantity)

  def crypt(quantity, group: "3")
    Line.new(Card.new(kind: :crypt, name: "Vampire G#{group}", card_type: "Vampire", crypt_group: group), quantity)
  end

  def library(quantity)
    Line.new(Card.new(kind: :library, name: "Library card", card_type: "Master"), quantity)
  end

  def legality(*lines)
    Deck::Legality.new(lines)
  end

  # A legal library, so only the crypt rule under test can fail.
  def with_library(*lines)
    legality(*lines, library(60))
  end

  test "crypt needs at least 12 cards and has no maximum (DECK-07)" do
    assert_equal [ :crypt_too_small ], with_library(crypt(11)).violations
    assert_empty with_library(crypt(12)).violations
    assert_empty with_library(crypt(40)).violations
    assert_equal 12, Deck::Legality::CRYPT_MIN
  end

  test "crypt copies count by quantity across lines (DECK-07)" do
    assert_equal [ :crypt_too_small ], with_library(crypt(5), crypt(6)).violations
    assert_empty with_library(crypt(5), crypt(7)).violations
    assert_equal 12, with_library(crypt(5), crypt(7)).crypt_total
  end

  test "library needs 60 to 90 cards (DECK-08)" do
    assert_equal [ :library_too_small ], legality(crypt(12), library(59)).violations
    assert_empty legality(crypt(12), library(60)).violations
    assert_empty legality(crypt(12), library(30), library(60)).violations
    assert_equal [ :library_too_large ], legality(crypt(12), library(91)).violations
    assert_equal 60..90, Deck::Legality::LIBRARY_RANGE
  end

  test "an empty deck breaks exactly the two minimums (DECK-07, DECK-08)" do
    empty = legality
    assert_equal %i[crypt_too_small library_too_small], empty.violations
    assert_not empty.legal?
    assert_empty empty.crypt_groups
  end

  test "crypt groups: one group or two consecutive ones (DECK-09)" do
    legal = { "G3" => %w[3], "G2+G3" => %w[2 3], "G6+G7" => %w[6 7] }
    illegal = { "G2+G4" => %w[2 4], "G2+G3+G4" => %w[2 3 4] }

    legal.each do |label, groups|
      assert_empty with_library(*groups.map { crypt(12, group: _1) }).violations, label
    end
    illegal.each do |label, groups|
      assert_equal [ :crypt_groups_invalid ], with_library(*groups.map { crypt(12, group: _1) }).violations, label
    end
  end

  test "groups_legal? applies the crypt group rule to any list of concrete groups (SUG-07, DECK-09)" do
    [ [], [ 3 ], [ 3, 3 ], [ 3, 4 ], [ 4, 3 ] ].each do |groups|
      assert Deck::Legality.groups_legal?(groups), groups.inspect
    end
    [ [ 1, 3 ], [ 1, 2, 3 ], [ 1, 10 ] ].each do |groups|
      assert_not Deck::Legality.groups_legal?(groups), groups.inspect
    end
  end

  test "ANY is neutral among crypt groups (DECK-09, DKB-05)" do
    assert_empty with_library(crypt(6, group: "3"), crypt(6, group: "ANY")).violations
    assert_empty with_library(crypt(12, group: "ANY")).violations
    assert_equal [ :crypt_groups_invalid ],
      with_library(crypt(4, group: "2"), crypt(4, group: "4"), crypt(4, group: "ANY")).violations
  end

  test "crypt_groups returns the concrete groups sorted, without ANY (DECK-09)" do
    lines = with_library(crypt(4, group: "5"), crypt(4, group: "ANY"), crypt(4, group: "4"), crypt(1, group: "5"))
    assert_equal [ 4, 5 ], lines.crypt_groups
  end

  test "groups compare as numbers, not text (DECK-09)" do
    assert_equal [ :crypt_groups_invalid ], with_library(crypt(6, group: "1"), crypt(6, group: "10")).violations
    assert_equal [ 1, 10 ], with_library(crypt(6, group: "10"), crypt(6, group: "1")).crypt_groups
  end

  test "a legal deck has no violations or messages (DECK-10)" do
    deck = with_library(crypt(12))
    assert deck.legal?
    assert_empty deck.violations
    assert_empty deck.messages
  end

  test "every violation has a pt-BR message with its counts (DECK-10)" do
    small = legality(crypt(4, group: "2"), crypt(4, group: "4"), library(59))
    large = legality(crypt(12), library(91))

    assert_equal %i[crypt_too_small library_too_small crypt_groups_invalid], small.violations
    assert_equal [
      "A cripta tem 8 cartas; o mínimo é 12.",
      "A biblioteca tem 59 cartas; o mínimo é 60.",
      "A cripta mistura os grupos 2, 4; use um único grupo ou dois grupos consecutivos."
    ], small.messages
    assert_equal [ "A biblioteca tem 91 cartas; o máximo é 90." ], large.messages
    %i[crypt_too_small library_too_small library_too_large crypt_groups_invalid].each do |key|
      assert I18n.exists?("decks.legality.#{key}", :"pt-BR"), "missing pt-BR message for #{key}"
    end
  end

  test "reads the lines of a saved deck" do
    deck = Deck.create!(user: users(:one), name: "Deck A")
    vampire = Card.create!(id: 200_001, kind: :crypt, name: "Alan Sovereign", card_type: "Vampire", crypt_group: "3")
    master = Card.create!(id: 100_001, kind: :library, name: "Abactor", card_type: "Master")
    deck.deck_cards.create!(card: vampire, quantity: 12)
    deck.deck_cards.create!(card: master, quantity: 90)

    legality = Deck::Legality.new(deck.lines)
    assert legality.legal?
    assert_equal [ 3 ], legality.crypt_groups
    assert_equal 90, legality.library_total
  end
end
