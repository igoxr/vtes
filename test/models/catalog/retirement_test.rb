require "test_helper"

# What a retired card or printing no longer reaches (SRC-09, Answers Q1).
class Catalog::RetirementTest < ActiveSupport::TestCase
  setup { assert import_catalog_fixture.success? }

  def names(**params)
    Catalog::CardSearch.new(kind: "library", **params).results.records.map(&:name)
  end

  def set_id(abbrev) = CardSet.find_by!(abbrev:).id

  # Retires every printing of .44 Magnum in the sets given.
  def retire_printings(*abbrevs)
    Printing.where(card_id: 100001, card_set_id: abbrevs.map { set_id(_1) }).update_all(retired_at: Time.current)
  end

  test "SRC-09 a retired card is absent from card search results" do
    assert_includes names, ".44 Magnum"

    Card.where(id: 100001).update_all(retired_at: Time.current)

    assert_not_includes names, ".44 Magnum"
    assert_empty names(q: "Magnum")
  end

  test "SRC-09 a retired card offers no value to the search filters" do
    assert_includes Catalog::FilterOptions.for("crypt").clans, "Avenger"

    Card.where(id: 200004).update_all(retired_at: Time.current)

    options = Catalog::FilterOptions.for("crypt")
    assert_not_includes options.clans, "Avenger"
    assert_not_includes options.disciplines.map(&:last), "jud"
  end

  test "SRC-09 a retired printing of an active card is ignored by the set and precon filters" do
    precon = "#{set_id("CE")}:PTo"
    assert_includes names(expansions: [ "CE" ]), ".44 Magnum"
    assert_includes Catalog::FilterOptions.for("library").precons.map(&:last), precon

    retire_printings("CE")

    assert_includes names, ".44 Magnum"
    assert_not_includes names(expansions: [ "CE" ]), ".44 Magnum"
    assert_not_includes names(precons: [ precon ]), ".44 Magnum"
    assert_not_includes Catalog::FilterOptions.for("library").precons.map(&:last), precon
  end

  test "SRC-09 a retired printing does not disqualify its card from the only-these-sets mode" do
    assert_not_includes names(expansions: [ "JYH" ], set_mode: "only"), ".44 Magnum"

    Printing.where(card_id: 100001).where.not(card_set_id: set_id("Jyhad")).update_all(retired_at: Time.current)

    assert_includes names(expansions: [ "JYH" ], set_mode: "only"), ".44 Magnum"
  end

  test "SRC-09 a retired printing is ignored by the date modes and by first print and reprint" do
    assert_includes names(expansions: [ "JYH" ], set_mode: "older"), ".44 Magnum"
    assert_includes names(expansions: [ "CE" ], print_status: "reprint"), ".44 Magnum"
    assert_not_includes names(expansions: [ "CE" ], print_status: "first"), ".44 Magnum"

    retire_printings("Jyhad")

    assert_not_includes names(expansions: [ "JYH" ], set_mode: "older"), ".44 Magnum"
    assert_not_includes names(expansions: [ "CE" ], print_status: "reprint"), ".44 Magnum"
    assert_includes names(expansions: [ "CE" ], print_status: "first"), ".44 Magnum"
  end
end
