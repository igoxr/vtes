require "test_helper"

class Deck::ValidationTest < ActiveSupport::TestCase
  Line = Data.define(:card, :quantity)

  def crypt(quantity, group: "3")
    Line.new(Card.new(kind: :crypt, name: "Vampire G#{group}", card_type: "Vampire", crypt_group: group), quantity)
  end

  def library(quantity)
    Line.new(Card.new(kind: :library, name: "Library card", card_type: "Master"), quantity)
  end

  def ruleset(**limits)
    Format::Ruleset.new(crypt_min: 12, library_min: 60, library_max: 90, crypt_group_span: 2, **limits)
  end

  def errors(*lines, **limits) = Deck::Validation.new(lines, ruleset: ruleset(**limits)).errors

  test "FMT-01 the limits come from the ruleset, not from the code" do
    lines = [ crypt(5, group: "1"), crypt(5, group: "3"), library(20) ]

    assert_empty errors(*lines, crypt_min: 10, library_min: 20, library_max: 20, crypt_group_span: 3)
    assert_equal %i[crypt_too_small library_too_small crypt_groups_invalid], errors(*lines).map(&:key)
  end

  test "FMT-02 a crypt below the minimum is one error with the count and the minimum" do
    found = errors(crypt(11), library(60))

    assert_equal [ :crypt_too_small ], found.map(&:key)
    assert_equal "A cripta tem 11 cartas; o mínimo é 12.", found.sole.message
  end

  test "FMT-08 a library outside the range is one error with the count and the limit" do
    assert_equal [ "A biblioteca tem 59 cartas; o mínimo é 60." ], errors(crypt(12), library(59)).map(&:message)
    assert_equal [ "A biblioteca tem 91 cartas; o máximo é 90." ], errors(crypt(12), library(91)).map(&:message)
    assert_empty errors(crypt(12), library(90))
  end

  test "FMT-10 groups beyond the span are one error naming them, with ANY ignored" do
    found = errors(crypt(4, group: "2"), crypt(4, group: "4"), crypt(4, group: "ANY"), library(60))

    assert_equal [ "A cripta mistura os grupos 2, 4; use um único grupo ou dois grupos consecutivos." ], found.map(&:message)
    assert_empty errors(crypt(6, group: "3"), crypt(6, group: "4"), crypt(1, group: "ANY"), library(60))
    assert_empty errors(crypt(6, group: "1"), crypt(6, group: "9"), library(60), crypt_group_span: nil)
  end
end
