require "test_helper"

class Twda::DeckTest < ActiveSupport::TestCase
  setup do
    @event = Twda::Event.create!(identity_key: "e1", name: "Basagan ng Bungo 2025", date: Date.new(2025, 11, 29))
  end

  def deck_attrs(**overrides)
    { external_id: SecureRandom.uuid, event: @event, name: "Saulot's Guidance Counselor", player: "Dante" }.merge(overrides)
  end

  def row(**overrides)
    { external_id: SecureRandom.uuid, twda_event_id: @event.id, name: "x", created_at: Time.current, updated_at: Time.current }.merge(overrides)
  end

  test "duplicate external_id violates the unique index" do
    Twda::Deck.create!(deck_attrs(external_id: "10008"))

    assert_raises(ActiveRecord::RecordNotUnique) { Twda::Deck.insert_all!([ row(external_id: "10008") ]) }
  end

  test "partial score violates CHECK" do
    assert_raises(ActiveRecord::StatementInvalid) do
      Twda::Deck.insert_all!([ row(score_round_gw: 1, score_round_vp: 3.0, score_finals_vp: 1.0) ])
    end
    assert_raises(ActiveRecord::StatementInvalid) { Twda::Deck.insert_all!([ row(score_win: true) ]) }
  end

  test "all-null and fully filled score are accepted" do
    plain = Twda::Deck.create!(deck_attrs)
    scored = Twda::Deck.create!(deck_attrs(score_round_gw: 1, score_round_vp: 3.0, score_finals_vp: 1.0, score_win: true))

    assert_not plain.score?
    assert scored.score?
    assert_equal BigDecimal("3.0"), scored.reload.score_round_vp
  end

  test "empty name is stored as received (D1) but nil is rejected" do
    deck = Twda::Deck.create!(deck_attrs(name: ""))

    assert_equal "", deck.reload.name
    assert_not Twda::Deck.new(deck_attrs(name: nil)).valid?
    assert_raises(ActiveRecord::NotNullViolation) { Twda::Deck.insert_all!([ row(name: nil) ]) }
  end

  test "deleting an event that has decks fails" do
    Twda::Deck.create!(deck_attrs)

    assert_raises(ActiveRecord::InvalidForeignKey) { Twda::Event.where(id: @event.id).delete_all }
    assert_raises(ActiveRecord::DeleteRestrictionError) { @event.destroy }
  end

  test "deleting a deck deletes its archetype tags" do
    deck = Twda::Deck.create!(deck_attrs)
    deck.archetype_disciplines.create!(discipline_abbrev: "for")

    assert_difference -> { Twda::ArchetypeDiscipline.count }, -1 do
      Twda::Deck.where(id: deck.id).delete_all
    end
  end

  test "duplicate tag for the same deck violates the unique index" do
    deck = Twda::Deck.create!(deck_attrs)
    deck.archetype_disciplines.create!(discipline_abbrev: "for")

    assert_raises(ActiveRecord::RecordNotUnique) do
      Twda::ArchetypeDiscipline.insert_all!([ { twda_deck_id: deck.id, discipline_abbrev: "for", created_at: Time.current, updated_at: Time.current } ])
    end
  end

  test "different tags for the same deck are accepted" do
    deck = Twda::Deck.create!(deck_attrs)
    deck.archetype_disciplines.create!(discipline_abbrev: "for")

    assert deck.archetype_disciplines.create!(discipline_abbrev: "pre").persisted?
  end

  test "to_param is the external id" do
    assert_equal "10008", Twda::Deck.new(external_id: "10008").to_param
    uuid = "0bbf344e-f63e-41bf-9b74-0fc82e91ae61"
    assert_equal uuid, Twda::Deck.new(external_id: uuid).to_param
  end

  test "display_name uses the pt-BR fallback for an empty name and keeps a filled name" do
    assert_equal "Deck sem nome de Dante", Twda::Deck.new(name: "", player: "Dante").display_name
    assert_equal "Deck sem nome", Twda::Deck.new(name: "", player: nil).display_name
    assert_equal "Saulot's Guidance Counselor", Twda::Deck.new(name: "Saulot's Guidance Counselor", player: "Dante").display_name
  end

  test "event has many decks" do
    deck = Twda::Deck.create!(deck_attrs)

    assert_equal [ deck ], @event.decks.to_a
    assert_equal @event, deck.event
  end

  test "STRAT-07 analysis code reads the effective strategy apart from the clan-and-discipline archetype" do
    reset_strategy_config!
    Twda::Deck.create!(deck_attrs(external_id: "s1", archetype_clan: "Ventrue", archetype_label: "Ventrue (dom)", auto_strategy: strategy("vote")))
    Twda::Deck.create!(deck_attrs(external_id: "s2"))

    decks = Twda::Deck.with_effective_strategy.order(:external_id).to_a

    assert_equal [ [ "s1", strategy("vote").id, "Ventrue (dom)" ], [ "s2", nil, nil ] ],
                 decks.map { [ _1.external_id, _1.effective_strategy_id, _1.archetype_label ] }
    assert_equal [ strategy("vote"), nil ], decks.map(&:effective_strategy)
    assert_equal strategy("vote").id, Twda::Deck.find_by!(external_id: "s1").effective_strategy_id
  end
end
