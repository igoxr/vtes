require "test_helper"

class User::StyleProfileTest < ActiveSupport::TestCase
  setup do
    @user = users(:one)
    @next_id = 400_000
  end

  def vampire(clans:, capacity: 5)
    card = Card.create!(id: @next_id += 1, kind: :crypt, name: "Vampire #{@next_id}", card_type: "Vampire",
      capacity:, crypt_group: "4")
    clans.each { card.card_clans.create!(clan: Clan.find_or_create_by!(name: _1)) }
    card
  end

  def library_card(types:, disciplines: [])
    card = Card.create!(id: @next_id += 1, kind: :library, name: "Library #{@next_id}", card_type: types.join("/"))
    types.each { card.card_card_types.create!(card_type: CardType.find_or_create_by!(name: _1)) }
    disciplines.each_with_index do |(abbrev, name), index|
      card.card_discipline_requirements.create!(discipline: Discipline.find_or_create_by!(abbrev:, name:), group: index)
    end
    card
  end

  def deck(*lines, user: @user)
    deck = Deck.create!(user:, name: "Deck #{@next_id += 1}")
    lines.each { |card, quantity| deck.deck_cards.create!(card:, quantity:) }
    deck
  end

  def profile(user = @user)
    User::StyleProfile.new(user)
  end

  # Statements the code issues, schema and transaction housekeeping aside.
  def query_count(&block)
    count = 0
    counter = ->(*, payload) { count += 1 unless %w[SCHEMA TRANSACTION].include?(payload[:name]) }
    ActiveSupport::Notifications.subscribed(counter, "sql.active_record", &block)
    count
  end

  test "copies add up across the owner's decks; another user's deck changes nothing (STY-01)" do
    tremere = vampire(clans: [ "Tremere" ])
    ventrue = vampire(clans: [ "Ventrue" ])
    dominate = library_card(types: [ "Action" ], disciplines: [ %w[dom Dominate] ])
    deck([ tremere, 2 ], [ ventrue, 1 ], [ dominate, 3 ])
    deck([ tremere, 1 ], [ dominate, 2 ])
    deck([ tremere, 10 ], [ ventrue, 10 ], [ dominate, 10 ], user: users(:two))

    subject = profile
    assert_equal 4, subject.crypt_total
    assert_equal 5, subject.library_total
    assert_equal({ "Tremere" => 3, "Ventrue" => 1 }, subject.dimensions["clan"])
    assert_equal({ "Action" => 5 }, subject.dimensions["type"])
    assert_equal({ "Dominate" => 5 }, subject.dimensions["discipline"])
  end

  test "shares are over the section total; multi-bucket cards count in each bucket (STY-02)" do
    deck([ vampire(clans: [ "Tremere" ]), 3 ], [ vampire(clans: %w[Tremere Ventrue]), 1 ],
      [ library_card(types: [ "Action Modifier", "Reaction" ], disciplines: [ %w[dom Dominate], %w[aus Auspex] ]), 2 ],
      [ library_card(types: [ "Master" ]), 2 ])

    subject = profile
    assert_equal Rational(1), subject.share("clan", "Tremere")
    assert_equal Rational(1, 4), subject.share("clan", "Ventrue")
    assert_equal Rational(5, 4), subject.dimensions["clan"].keys.sum { subject.share("clan", _1) }
    assert_equal Rational(1, 2), subject.share("type", "Action Modifier")
    assert_equal Rational(1, 2), subject.share("type", "Reaction")
    assert_equal Rational(1, 2), subject.share("type", "Master")
    assert_equal Rational(1, 2), subject.share("discipline", "Dominate")
    assert_equal Rational(1, 2), subject.share("discipline", "Auspex")
    assert_equal Rational(1, 2), subject.share("discipline", :none)
    assert_equal({ "Auspex" => 2, "Dominate" => 2, none: 2 }, subject.dimensions["discipline"])
    assert_equal Rational(0), subject.share("clan", "Brujah")
  end

  test "section totals and the copy-weighted capacity average with 2 decimals (STY-03)" do
    deck([ vampire(clans: [ "Brujah" ], capacity: 3), 2 ], [ vampire(clans: [ "Brujah" ], capacity: 10), 1 ],
      [ vampire(clans: [ "Brujah" ], capacity: nil), 4 ], [ library_card(types: [ "Master" ]), 7 ])

    subject = profile
    assert_equal 7, subject.crypt_total
    assert_equal 7, subject.library_total
    assert_equal 5.33, subject.capacity_average # (2 * 3 + 10) / 3; the card without capacity is left out
  end

  test "no average when no crypt card has a capacity (STY-03)" do
    deck([ vampire(clans: [ "Brujah" ], capacity: nil), 2 ], [ library_card(types: [ "Master" ]), 1 ])

    assert_nil profile.capacity_average
  end

  test "an owner without decks, or with empty decks only, has an empty profile (STY-04)" do
    loner = users(:two)
    assert profile(loner).empty?
    assert_equal({}, profile(loner).dimensions)

    deck(user: loner)
    deck(user: loner)
    assert profile(loner).empty?
    assert_equal({}, profile(loner).dimensions)
    assert_nil profile(loner).capacity_average
  end

  test "an empty deck next to a full one leaves the denominators alone (STY-04)" do
    deck([ vampire(clans: [ "Malkavian" ]), 2 ], [ library_card(types: [ "Master" ]), 4 ])
    before = profile
    deck
    after = profile

    assert_not after.empty?
    assert_equal [ before.crypt_total, before.library_total, before.dimensions ],
      [ after.crypt_total, after.library_total, after.dimensions ]
    assert_equal Rational(1), after.share("clan", "Malkavian")
  end

  test "each profile reads the current lines, with no cache (STY-05)" do
    line = deck([ vampire(clans: [ "Toreador" ]), 2 ]).deck_cards.first
    first = profile
    line.update!(quantity: 3)

    assert_equal 2, first.crypt_total
    assert_equal 3, profile.crypt_total
    assert_equal({ "Toreador" => 3 }, profile.dimensions["clan"])
  end

  test "reading the profile changes no deck line nor deck (STY-13)" do
    deck([ vampire(clans: [ "Toreador" ]), 2 ], [ library_card(types: [ "Action" ], disciplines: [ %w[pre Presence] ]), 1 ])

    assert_no_changes -> { [ DeckCard.order(:id).pluck(:id, :quantity, :updated_at), Deck.order(:id).pluck(:updated_at) ] } do
      subject = profile
      subject.dimensions
      subject.share("clan", "Toreador")
      subject.capacity_average
    end
  end

  test "the number of queries does not grow with the number of decks (STY-05)" do
    build = -> { deck([ vampire(clans: [ "Nosferatu" ]), 1 ], [ library_card(types: [ "Action" ], disciplines: [ %w[obf Obfuscate] ]), 1 ]) }
    build.call
    one = query_count { profile.dimensions }
    2.times { build.call }

    assert_queries_count(one) { assert_equal 3, profile.crypt_total }
  end

  test "LAY-93 the signature lists every clan tied at the most copies, the two top types and the three top disciplines" do
    nosferatu = vampire(clans: [ "Nosferatu" ])
    ravnos = vampire(clans: [ "Ravnos" ])
    lasombra = vampire(clans: [ "Lasombra" ])
    combat = library_card(types: [ "Combat" ], disciplines: [ %w[pot Potence], %w[obf Obfuscate] ])
    reaction = library_card(types: [ "Reaction" ], disciplines: [ %w[ani Animalism] ])
    master = library_card(types: [ "Master" ], disciplines: [ %w[dom Dominate] ])
    deck([ nosferatu, 2 ], [ ravnos, 2 ], [ lasombra, 1 ], [ combat, 4 ], [ reaction, 3 ], [ master, 1 ])

    signature = profile.signature

    assert_equal %w[Nosferatu Ravnos], signature.clans
    assert_equal %w[Combat Reaction], signature.types
    assert_equal %w[Obfuscate Potence Animalism], signature.disciplines
  end

  test "LAY-93 a single clan or type stands alone and fewer than three disciplines are all listed" do
    deck([ vampire(clans: [ "Ventrue" ]), 3 ], [ library_card(types: [ "Action" ], disciplines: [ %w[dom Dominate] ]), 2 ])

    signature = profile.signature

    assert_equal [ "Ventrue" ], signature.clans
    assert_equal [ "Action" ], signature.types
    assert_equal [ "Dominate" ], signature.disciplines
  end

  test "LAY-93 Sem disciplina never counts, even as the bucket with the most copies" do
    deck([ library_card(types: [ "Master" ]), 5 ], [ library_card(types: [ "Action" ], disciplines: [ %w[aus Auspex] ]), 1 ])

    assert_equal [ "Auspex" ], profile.signature.disciplines

    deck([ library_card(types: [ "Master" ]), 2 ], user: users(:two))

    assert_empty profile(users(:two)).signature.disciplines
    assert_equal [ "Master" ], profile(users(:two)).signature.types
  end

  test "LAY-93 only a crypt gives only the clans, only a library gives no clan, and no card gives an empty signature" do
    deck([ vampire(clans: [ "Ventrue" ]), 1 ])

    signature = profile.signature
    assert_equal [ [ "Ventrue" ], [], [] ], [ signature.clans, signature.types, signature.disciplines ]

    deck([ library_card(types: [ "Action" ]), 1 ], user: users(:two))

    signature = profile(users(:two)).signature
    assert_equal [ [], [ "Action" ], [] ], [ signature.clans, signature.types, signature.disciplines ]
    assert_predicate profile(users(:unconfirmed)).signature, :empty?
  end
end
