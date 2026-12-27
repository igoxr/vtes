require "test_helper"

class Collection::PrintingReferenceTest < ActiveSupport::TestCase
  Reference = Collection::PrintingReference::Reference

  setup do
    @v5 = CardSet.create!(abbrev: "V5", vekn_id: 1, release_date: Date.new(2020, 11, 30))
    @kot = CardSet.create!(abbrev: "KoT", vekn_id: 2, release_date: Date.new(2002, 1, 1))
    @abactor = Card.create!(id: 100_001, kind: :library, name: "Abactor", card_type: "Action")
    @lodin = Card.create!(id: 100_002, kind: :library, name: "Lodin (Olaf Holte)", card_type: "Master")
    @anson_base = Card.create!(id: 200_001, kind: :crypt, name: "Anson", card_type: "Vampire", crypt_group: "3")
    @anson_adv = Card.create!(id: 200_002, kind: :crypt, name: "Anson", card_type: "Vampire", crypt_group: "3", advanced: true)
    @abactor_v5 = Printing.create!(card: @abactor, card_set: @v5)
    @lodin_v5 = Printing.create!(card: @lodin, card_set: @v5)
    @base_kot = Printing.create!(card: @anson_base, card_set: @kot)
    @adv_kot = Printing.create!(card: @anson_adv, card_set: @kot)
  end

  def ref(set, name, card_id = nil)
    Reference.new(set_abbrev: set, card_id: card_id, card_name: name)
  end

  def resolve_one(reference)
    Collection::PrintingReference.resolve([ reference ]).fetch(reference)
  end

  test "a unique name in its set resolves to its printing" do
    assert_equal @abactor_v5, resolve_one(ref("V5", "Abactor"))
  end

  test "an unknown set is not found" do
    assert_equal :not_found, resolve_one(ref("XX", "Abactor"))
  end

  test "a known set without that card is not found" do
    assert_equal :not_found, resolve_one(ref("KoT", "Abactor"))
  end

  test "the name match is exact: case and accents matter" do
    assert_equal :not_found, resolve_one(ref("V5", "abactor"))
    assert_equal :not_found, resolve_one(ref("V5", "ABACTOR"))
    assert_equal :not_found, resolve_one(ref("V5", "Abáctor"))
  end

  test "a name with its own parentheses resolves by name" do
    assert_equal @lodin_v5, resolve_one(ref("V5", "Lodin (Olaf Holte)"))
  end

  test "SRC-18 by name the active printing wins over a retired homonym; by card_id the retired one resolves" do
    @base_kot.update!(retired_at: Time.current)

    assert_equal @adv_kot, resolve_one(ref("KoT", "Anson"))
    assert_equal @base_kot, resolve_one(ref("KoT", "Anson", 200_001))

    @adv_kot.update!(retired_at: Time.current)
    assert_equal :ambiguous, resolve_one(ref("KoT", "Anson"))
    @abactor_v5.update!(retired_at: Time.current)
    assert_equal @abactor_v5, resolve_one(ref("V5", "Abactor"))
  end

  test "two printings with one name in a set are ambiguous by plain name" do
    assert_equal :ambiguous, resolve_one(ref("KoT", "Anson"))
  end

  test "card_id plus set resolves each printing of a base and advanced pair" do
    assert_equal @base_kot, resolve_one(ref("KoT", "Anson", 200_001))
    assert_equal @adv_kot, resolve_one(ref("KoT", "Anson", 200_002))
  end

  test "with card_id the name is informative: wrong or blank names still resolve" do
    assert_equal @base_kot, resolve_one(ref("KoT", "Wrong Name", 200_001))
    assert_equal @base_kot, resolve_one(ref("KoT", "", 200_001))
    assert_equal @abactor_v5, resolve_one(ref("V5", nil, 100_001))
  end

  test "card_id of a card not printed in that set is not found" do
    assert_equal :not_found, resolve_one(ref("V5", "Anson", 200_001))
  end

  test "an unknown card_id is not found, even when the name exists" do
    assert_equal :not_found, resolve_one(ref("V5", "Abactor", 999_999))
  end

  test "mixed references resolve together and duplicates collapse" do
    refs = [ ref("V5", "Abactor"), ref("KoT", "Anson", 200_002), ref("KoT", "Anson"), ref("XX", "Nope"), ref("V5", "Abactor") ]
    result = Collection::PrintingReference.resolve(refs)

    assert_equal 4, result.size
    assert_equal @abactor_v5, result[refs[0]]
    assert_equal @adv_kot, result[refs[1]]
    assert_equal :ambiguous, result[refs[2]]
    assert_equal :not_found, result[refs[3]]
  end

  test "no references run no queries" do
    assert_queries_count(0) { assert_equal({}, Collection::PrintingReference.resolve([])) }
  end

  test "resolve runs a bounded number of queries for any number of references" do
    few = [ ref("V5", "Abactor"), ref("KoT", "Anson", 200_001) ]
    many = few + (1..300).flat_map { |i| [ ref("S#{i}", "Card #{i}"), ref("S#{i}", "Card #{i}", 300_000 + i) ] }

    assert_queries_count(2) { Collection::PrintingReference.resolve(few) }
    assert_queries_count(2) { Collection::PrintingReference.resolve(many) }
  end
end
