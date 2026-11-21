require "test_helper"

class CardSetTest < ActiveSupport::TestCase
  test "requires abbrev" do
    set = CardSet.new(abbrev: "")
    assert_not set.valid?
    assert set.errors.added?(:abbrev, :blank)
  end

  test "rejects duplicate abbrev in the model and in the database" do
    CardSet.create!(abbrev: "Jyhad", vekn_id: 1)

    duplicate = CardSet.new(abbrev: "Jyhad")
    assert_not duplicate.valid?
    assert duplicate.errors.added?(:abbrev, :taken, value: "Jyhad")
    assert_raises(ActiveRecord::RecordNotUnique) { duplicate.save(validate: false) }
  end

  test "vekn_id is optional for derived sets and unique when present" do
    derived = CardSet.create!(abbrev: "POD", derived: true)
    other_derived = CardSet.create!(abbrev: "Promo-20200101", derived: true)
    assert_nil derived.reload.vekn_id
    assert_nil other_derived.reload.vekn_id

    CardSet.create!(abbrev: "Jyhad", vekn_id: 1)
    assert_raises(ActiveRecord::RecordNotUnique) do
      CardSet.new(abbrev: "VTES", vekn_id: 1).save(validate: false)
    end
  end

  test "derived defaults to false" do
    assert_equal false, CardSet.create!(abbrev: "Jyhad").reload.derived
  end

  test "database provides unaccent" do
    assert_equal "Celeste", CardSet.connection.select_value("SELECT unaccent('Céleste')")
  end
end
