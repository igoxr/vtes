require "test_helper"

class Banlist::ColumnRemovalTest < ActiveSupport::TestCase
  setup do
    @card = Card.create!(id: 100_980, kind: :library, name: "Parity Card", card_type: "Master")
    ban!(@card, 2008)
  end

  def check(years) = Banlist::ColumnParity.check!(years)

  test "FMT-31 the removal goes on when every column value is an active ban of the same year" do
    assert_nil check(@card.id => "2008")
    assert_nil check({})
  end

  test "FMT-31 a column value without a matching banlist entry aborts the removal" do
    assert_raises(Banlist::ColumnParity::Mismatch) { check(@card.id => "2009") }
    error = assert_raises(Banlist::ColumnParity::Mismatch) { check(@card.id => "2008", 100_981 => "2008") }
    assert_match "100981", error.message

    Banlist.current.entries.update_all(lifted_year: 2010)
    assert_raises(Banlist::ColumnParity::Mismatch) { Banlist::ColumnParity.check!({ @card.id => "2008" }, banlist: Banlist.find(Banlist.current.id)) }
    assert_raises(Banlist::ColumnParity::Mismatch) { Banlist::ColumnParity.check!({ @card.id => "2008" }, banlist: nil) }
  end

  test "FMT-29 card bans are persisted only in the banlist tables" do
    assert_not_includes Card.column_names, "banned"

    assert import_catalog_fixture.success?

    assert_equal 0, CardAttribute.where(category: "trait", value: "banned").count
    assert Banlist.current.active_years.any?
  end
end
