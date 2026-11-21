require "test_helper"

class DisciplineTest < ActiveSupport::TestCase
  setup do
    @potence = Discipline.create!(abbrev: "pot", name: "Potence")
    @presence = Discipline.create!(abbrev: "pre", name: "Presence")
  end

  def crypt_card
    Card.create!(id: 200_001, kind: :crypt, name: "Aabbt Kindred", card_type: "Vampire")
  end

  def library_card(name)
    Card.create!(id: 100_000 + Card.count + 1, kind: :library, name: name, card_type: "Action")
  end

  test "abbrev and name are unique" do
    duplicate = Discipline.new(abbrev: "pot", name: "Potence")
    assert_not duplicate.valid?
    assert duplicate.errors.added?(:abbrev, :taken, value: "pot")
    assert duplicate.errors.added?(:name, :taken, value: "Potence")
    assert_raises(ActiveRecord::RecordNotUnique) { Discipline.new(abbrev: "pot", name: "Other").save(validate: false) }
    assert_raises(ActiveRecord::RecordNotUnique) { Discipline.new(abbrev: "oth", name: "Potence").save(validate: false) }
  end

  test "crypt discipline level must be inferior or superior" do
    card = crypt_card
    assert CardDiscipline.create!(card: card, discipline: @potence, level: "inferior")
    assert CardDiscipline.create!(card: card, discipline: @presence, level: "superior")

    invalid = CardDiscipline.new(card: card, discipline: Discipline.create!(abbrev: "aus", name: "Auspex"), level: "master")
    assert_not invalid.valid?
    assert invalid.errors.added?(:level, :inclusion, value: "master")
    error = assert_raises(ActiveRecord::CheckViolation) { invalid.save(validate: false) }
    assert_match "card_disciplines_level", error.message
  end

  test "rejects the same discipline twice on one crypt card" do
    card = crypt_card
    CardDiscipline.create!(card: card, discipline: @potence, level: "inferior")
    assert_raises(ActiveRecord::RecordNotUnique) do
      CardDiscipline.create!(card: card, discipline: @potence, level: "superior")
    end
  end

  test "Potence & Presence is one group with two rows" do
    card = library_card("Majesty")
    CardDisciplineRequirement.create!(card: card, discipline: @potence, group: 0)
    CardDisciplineRequirement.create!(card: card, discipline: @presence, group: 0)

    groups = card.card_discipline_requirements.group_by(&:group)
    assert_equal [ 0 ], groups.keys
    assert_equal %w[Potence Presence], groups[0].map { |row| row.discipline.name }.sort
  end

  test "Visceratika/Thaumaturgy are alternative groups" do
    visceratika = Discipline.create!(abbrev: "vis", name: "Visceratika")
    thaumaturgy = Discipline.create!(abbrev: "tha", name: "Thaumaturgy")
    card = library_card("Alternative")
    CardDisciplineRequirement.create!(card: card, discipline: visceratika, group: 0)
    CardDisciplineRequirement.create!(card: card, discipline: thaumaturgy, group: 1)

    groups = card.card_discipline_requirements.group_by(&:group).transform_values { |rows| rows.map { |row| row.discipline.name } }
    assert_equal({ 0 => [ "Visceratika" ], 1 => [ "Thaumaturgy" ] }, groups)
  end

  test "rejects the same discipline twice in one requirement group" do
    card = library_card("Repeated")
    CardDisciplineRequirement.create!(card: card, discipline: @potence, group: 0)
    assert_raises(ActiveRecord::RecordNotUnique) do
      CardDisciplineRequirement.create!(card: card, discipline: @potence, group: 0)
    end
  end
end
