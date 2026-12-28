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

  def errors(*lines, **limits) = Deck::Validation.new(lines, ruleset: ruleset(**limits), banlist: Banlist.current).errors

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

  def card(id, name, **attributes)
    Card.create!(id:, kind: :library, name:, card_type: "Master", **attributes)
  end

  def validate(lines, banlist: Banlist.current, ruleset: formats(:standard).current_ruleset)
    Deck::Validation.new(lines, ruleset:, banlist:).call
  end

  test "FMT-09 each banned card is one error naming it, however many lines it has" do
    anthelios = card(100_910, "Anthelios")
    gypsies = card(100_911, "Gypsies")
    lifted = card(100_912, "Terrorists")
    ban!(anthelios, 2016)
    ban!(gypsies)
    ban!(lifted, 1996, lifted: 2020)

    result = validate([ crypt(12), library(60), Line.new(gypsies, 2), Line.new(anthelios, 1), Line.new(anthelios, 1), Line.new(lifted, 1) ])

    assert_equal [ "Carta banida: Anthelios.", "Carta banida: Gypsies." ], result.errors.map(&:message)
    assert_not result.valid
  end

  test "FMT-04 a retired card and a card absent from the catalog are errors naming them" do
    retired = card(100_913, "Old Card", retired_at: Time.current)
    missing = Deck::TextImport::MissingLine.new(name: "Nonexistent Thing", quantity: 3)

    result = validate([ crypt(12), library(60), Line.new(retired, 1), missing ])

    assert_equal [ "Carta retirada do catálogo: Old Card.", "Carta inexistente no catálogo: Nonexistent Thing." ], result.errors.map(&:message)
    assert_not result.valid
  end

  test "FMT-04 an import preview judges the name that matches no card" do
    card(100_914, "Real Card")
    preview = Deck::TextImport.call("Crypt\nLibrary\n1x Real Card\n2x Nonexistent Thing\n")

    messages = Deck::Legality.new(preview.legality_lines).messages

    assert_includes messages, "Carta inexistente no catálogo: Nonexistent Thing."
  end

  test "FMT-03 a validation returns valid, errors, warnings, both versions and the time" do
    freeze_time do
      result = Deck::Validation.new([ crypt(12), library(60) ], ruleset: formats(:standard).current_ruleset, banlist: Banlist.current)
        .call(warnings: [ :outdated ])

      assert result.valid
      assert_empty result.errors
      assert_equal [ :outdated ], result.warnings
      assert_equal 1, result.ruleset_version
      assert_equal 1, result.banlist_version
      assert_equal Time.current, result.validated_at
    end
  end

  test "FMT-13 without a ruleset or a banlist the deck is not validated nor legal" do
    lines = [ crypt(12), library(60) ]

    [ { ruleset: nil }, { banlist: nil } ].each do |absent|
      result = validate(lines, **absent)

      assert_not result.valid, absent.inspect
      assert_equal [ "Não foi possível validar o deck: as regras do formato ou a lista de banidas não estão carregadas." ], result.errors.map(&:message)
    end
    legality = Deck::Legality.new(lines, ruleset: nil)
    assert_not legality.legal?
    assert_not legality.validated?
  end
end
