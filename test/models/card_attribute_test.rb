require "test_helper"

class CardAttributeTest < ActiveSupport::TestCase
  setup do
    @card = Card.create!(id: 200_001, kind: :crypt, name: "Aabbt Kindred", card_type: "Vampire")
  end

  test "rejects a category outside sect, title and trait" do
    attribute = CardAttribute.new(card: @card, category: "clan", value: "Ministry")
    assert_not attribute.valid?
    assert attribute.errors.added?(:category, :inclusion, value: "clan")
    error = assert_raises(ActiveRecord::CheckViolation) { attribute.save(validate: false) }
    assert_match "card_attributes_category", error.message
  end

  test "rejects a duplicate card, category and value" do
    CardAttribute.create!(card: @card, category: "sect", value: "Independent")
    assert_raises(ActiveRecord::RecordNotUnique) do
      CardAttribute.create!(card: @card, category: "sect", value: "Independent")
    end
  end

  test "sects, titles and traits return only their category" do
    CardAttribute.create!(card: @card, category: "sect", value: "Camarilla")
    CardAttribute.create!(card: @card, category: "title", value: "Prince")
    CardAttribute.create!(card: @card, category: "trait", value: "advanced")
    CardAttribute.create!(card: @card, category: "trait", value: "banned")

    assert_equal [ "Camarilla" ], @card.sects.map(&:value)
    assert_equal [ "Prince" ], @card.titles.map(&:value)
    assert_equal %w[advanced banned], @card.traits.map(&:value).sort
  end
end
