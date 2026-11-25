require "test_helper"

class Twda::DeckCardTest < ActiveSupport::TestCase
  setup do
    event = Twda::Event.create!(identity_key: "e1", name: "Evento", date: Date.new(2025, 11, 29))
    @deck = Twda::Deck.create!(external_id: "d1", event:, name: "Deck")
    @card = Card.create!(id: 100_001, kind: :library, name: "Abactor", card_type: "Action")
  end

  # A failed statement aborts the test transaction; a savepoint keeps it usable.
  def assert_db_raises(error, &block)
    assert_raises(error) { Twda::DeckCard.transaction(requires_new: true, &block) }
  end

  def build(**attrs)
    Twda::DeckCard.new({ deck: @deck, card: @card, external_card_id: 100_001, kind: "library", count: 1,
                         position: 0, printed_name: "Abactor" }.merge(attrs))
  end

  test "count accepts 1 and 999 and the database rejects 0 and 1000" do
    assert build(count: 1).save!
    assert build(count: 999, external_card_id: 2).save!
    assert_db_raises(ActiveRecord::StatementInvalid) { build(count: 0, external_card_id: 3).save!(validate: false) }
    assert_db_raises(ActiveRecord::StatementInvalid) { build(count: 1000, external_card_id: 4).save!(validate: false) }
  end

  test "kind outside crypt and library violates CHECK" do
    assert build(kind: "crypt").save!
    assert_db_raises(ActiveRecord::StatementInvalid) { build(kind: "other", external_card_id: 5).save!(validate: false) }
  end

  test "the same external card twice in a deck violates the unique index" do
    build.save!

    assert_db_raises(ActiveRecord::RecordNotUnique) { build(position: 1).save!(validate: false) }
  end

  test "the same external card in another deck is accepted" do
    other = Twda::Deck.create!(external_id: "d2", event: @deck.event, name: "Outro")
    build.save!

    assert build(deck: other).save!
  end

  test "required columns are enforced by the database" do
    %i[external_card_id kind count position printed_name].each do |column|
      assert_db_raises(ActiveRecord::NotNullViolation) { build(column => nil).save!(validate: false) }
    end
  end

  test "line without card is saved and is not resolved" do
    line = build(card: nil, external_card_id: 999_999)
    line.save!

    assert_nil line.reload.card_id
    assert_not line.resolved?
    assert build.tap(&:save!).resolved?
  end

  test "deleting a referenced card keeps the line with the snapshot and a nil card_id" do
    line = build(suffix: "(Adv)", unicity_suffix: "(Unique)", card_types: "Action/Reaction", comment: "nota")
    line.save!

    Card.where(id: @card.id).delete_all

    line.reload
    assert_nil line.card_id
    assert_not line.resolved?
    assert_equal [ 100_001, "Abactor", "(Adv)", "(Unique)", "Action/Reaction", "nota" ],
                 line.attributes.values_at("external_card_id", "printed_name", "suffix", "unicity_suffix", "card_types", "comment")
  end

  test "deleting the deck deletes its lines" do
    build.save!

    assert_difference -> { Twda::DeckCard.count }, -1 do
      Twda::Deck.where(id: @deck.id).delete_all
    end
  end

  test "deck_cards come in position order" do
    build(external_card_id: 3, position: 2, printed_name: "C").save!
    build(external_card_id: 1, position: 0, printed_name: "A").save!
    build(external_card_id: 2, position: 1, printed_name: "B").save!

    assert_equal %w[A B C], @deck.reload.deck_cards.map(&:printed_name)
    assert_equal "library", @deck.deck_cards.first.section
  end
end
