require "test_helper"

class Catalog::CardReferenceTest < ActiveSupport::TestCase
  Reference = Catalog::CardReference::Reference

  setup do
    @blood_doll = library(100_001, "Blood Doll")
    @operation = library(100_002, "419 Operation")
    @diary = library(100_003, "Khazar's Diary (Endless Night)")
    @corine = crypt(200_001, "Corine Marcón", group: "3")
    @alan = crypt(200_002, "Alan Sovereign", group: "3")
    @alan_adv = crypt(200_003, "Alan Sovereign", group: "3", advanced: true)
    @theo_g2 = crypt(200_004, "Theo Bell", group: "2")
    @theo_g2_adv = crypt(200_005, "Theo Bell", group: "2", advanced: true)
    @theo_g6 = crypt(200_006, "Theo Bell", group: "6")
    @lodin = crypt(200_007, "Lodin (Olaf Holte)", group: "4")
    @gilbert = crypt(200_008, "Gilbert Duane", group: "2")
    @gilbert_g6 = crypt(200_009, "Gilbert Duane", group: "6")
    @any = crypt(200_010, "Anarch Free Agent", group: "ANY")
    @any_adv = crypt(200_011, "Ambrogino Giovanni", group: "ANY", advanced: true)
    Card.update_all("name_search = unaccent(name)")
  end

  def crypt(id, name, group:, advanced: false)
    Card.create!(id:, kind: :crypt, name:, card_type: "Vampire", crypt_group: group, advanced:, capacity: 5)
  end

  def ref(kind, name) = Catalog::CardReference.parse(kind, name)

  def library(id, name)
    Card.create!(id:, kind: :library, name:, card_type: "Master")
  end

  def parse(text, kind: :crypt)
    Catalog::CardReference.parse(kind, text)
  end

  def resolve_one(kind, text)
    reference = parse(text, kind:)
    Catalog::CardReference.resolve([ reference ]).fetch(reference)
  end

  test "parse reads a trailing group and advanced qualifier (DECK-13)" do
    assert_equal Reference.new(kind: "crypt", name: "Alan Sovereign", group: "3", advanced: true), parse("Alan Sovereign (G3 ADV)")
    assert_equal Reference.new(kind: "crypt", name: "X", group: "2", advanced: false), parse("X (G2)")
    assert_equal Reference.new(kind: "crypt", name: "X", group: nil, advanced: true), parse("X (ADV)")
    assert_equal Reference.new(kind: "crypt", name: "X", group: "ANY", advanced: false), parse("X (GANY)")
    assert_equal Reference.new(kind: "crypt", name: "X", group: nil, advanced: nil), parse("  X  ")
  end

  test "parse keeps parentheses that belong to the name (DECK-13)" do
    assert_equal Reference.new(kind: "crypt", name: "Lodin (Olaf Holte)", group: nil, advanced: nil), parse("Lodin (Olaf Holte)")
    assert_equal Reference.new(kind: "library", name: "Khazar's Diary (Endless Night)", group: nil, advanced: nil),
                 parse("Khazar's Diary (Endless Night)", kind: :library)
    assert_equal Reference.new(kind: "crypt", name: "Lodin (Olaf Holte)", group: "4", advanced: false), parse("Lodin (Olaf Holte) (G4)")
    assert_equal "Name ()", parse("Name ()").name
  end

  test "label: library name, crypt with group and advanced, ANY without group (AD-011)" do
    assert_equal "Blood Doll", Catalog::CardReference.label(@blood_doll)
    assert_equal "Alan Sovereign (G3)", Catalog::CardReference.label(@alan)
    assert_equal "Alan Sovereign (G3 ADV)", Catalog::CardReference.label(@alan_adv)
    assert_equal "Anarch Free Agent", Catalog::CardReference.label(@any)
    assert_equal "Ambrogino Giovanni (ADV)", Catalog::CardReference.label(@any_adv)
    assert_equal "Lodin (Olaf Holte) (G4)", Catalog::CardReference.label(@lodin)
  end

  test "resolve: unique names, ignoring case and accents (DECK-13)" do
    assert_equal @blood_doll, resolve_one(:library, "Blood Doll")
    assert_equal @blood_doll, resolve_one(:library, "BLOOD doll")
    assert_equal @operation, resolve_one(:library, "419 Operation")
    assert_equal @corine, resolve_one(:crypt, "corine marcon")
    assert_equal @corine, resolve_one(:crypt, "Corine Marcón (G3)")
    assert_equal @lodin, resolve_one(:crypt, "Lodin (Olaf Holte)")
  end

  test "resolve: unknown name or wrong kind is not found (DECK-14)" do
    assert_equal :not_found, resolve_one(:library, "No Such Card")
    assert_equal :not_found, resolve_one(:crypt, "Blood Doll")
    assert_equal :not_found, resolve_one(:library, "Alan Sovereign")
    assert_equal :not_found, resolve_one(:crypt, "Alan Sovereign (G4)")
  end

  test "resolve: a plain name shared by several cards returns every candidate (DECK-14)" do
    assert_equal [ @alan, @alan_adv ], resolve_one(:crypt, "Alan Sovereign")
    assert_equal [ @theo_g2, @theo_g2_adv, @theo_g6 ], resolve_one(:crypt, "Theo Bell")
    assert_equal [ @gilbert, @gilbert_g6 ], resolve_one(:crypt, "Gilbert Duane")
  end

  test "resolve: qualifiers pick one card of a homonym set (DECK-14, DECK-17)" do
    assert_equal @theo_g6, resolve_one(:crypt, "Theo Bell (G6)")
    assert_equal @theo_g2, resolve_one(:crypt, "Theo Bell (G2)")
    assert_equal @theo_g2_adv, resolve_one(:crypt, "Theo Bell (G2 ADV)")
    assert_equal @alan, resolve_one(:crypt, "Alan Sovereign (G3)")
    assert_equal @alan_adv, resolve_one(:crypt, "Alan Sovereign (ADV)")
    assert_equal @gilbert_g6, resolve_one(:crypt, "Gilbert Duane (G6)")
    assert_equal @any, resolve_one(:crypt, "Anarch Free Agent")
    assert_equal @any_adv, resolve_one(:crypt, "Ambrogino Giovanni (ADV)")
  end

  test "resolve: a leading article finds the catalog form 'Name, The', and the written form finds it too (DECK-13)" do
    coven = library(100_020, "Coven, The")
    anarch = library(100_021, "Anarch Manifesto, An")
    Card.update_all("name_search = unaccent(name)")

    result = Catalog::CardReference.resolve([ ref("library", "The Coven"), ref("library", "the COVEN"), ref("library", "Coven, The"),
                                              ref("library", "An Anarch Manifesto") ])

    assert_equal [ coven, coven, coven, anarch ], result.values
    assert_equal :not_found, Catalog::CardReference.resolve([ ref("crypt", "The Coven") ]).values.first
  end

  test "resolve: the name as written wins over the article form, and a trailing article finds a leading one (DECK-13, DECK-14)" do
    exact = library(100_022, "The Rack")
    other = library(100_023, "Rack, The")
    Card.update_all("name_search = unaccent(name)")

    result = Catalog::CardReference.resolve([ ref("library", "The Rack"), ref("library", "Rack, The") ])

    assert_equal [ exact, other ], result.values
    assert_equal exact, Catalog::CardReference.resolve([ ref("library", "The Rack") ]).values.first
    only_leading = library(100_024, "The Slaughterhouse")
    Card.update_all("name_search = unaccent(name)")
    assert_equal only_leading, Catalog::CardReference.resolve([ ref("library", "Slaughterhouse, The") ]).values.first
  end

  test "SRC-18 the active card wins over a retired homonym, and a retired card alone still resolves" do
    reprint = library(100_030, "Blood Doll")
    Card.update_all("name_search = unaccent(name)")
    @blood_doll.update!(retired_at: Time.current)

    assert_equal reprint, resolve_one(:library, "Blood Doll")
    reprint.update!(retired_at: Time.current)
    assert_equal [ @blood_doll, reprint ], resolve_one(:library, "Blood Doll")

    @theo_g2.update!(retired_at: Time.current)
    assert_equal @theo_g2, resolve_one(:crypt, "Theo Bell (G2)")
    assert_equal @theo_g6, resolve_one(:crypt, "Theo Bell (G6)")
  end

  test "the label of every card resolves back to that same card (DECK-17)" do
    cards = Card.order(:id).to_a
    references = cards.map { Catalog::CardReference.parse(_1.kind, Catalog::CardReference.label(_1)) }
    resolved = Catalog::CardReference.resolve(references)

    cards.zip(references).each do |card, reference|
      assert_equal card, resolved.fetch(reference), Catalog::CardReference.label(card)
    end
  end

  test "resolve runs one query for any number of references" do
    references = Card.all.map { Catalog::CardReference.parse(_1.kind, Catalog::CardReference.label(_1)) } +
                 [ parse("Theo Bell"), parse("Nobody", kind: :library) ]

    queries = []
    callback = ->(*, payload) { queries << payload[:sql] unless payload[:name] == "SCHEMA" }
    ActiveSupport::Notifications.subscribed(callback, "sql.active_record") do
      Catalog::CardReference.resolve(references)
    end
    assert_equal 1, queries.size

    assert_equal({}, Catalog::CardReference.resolve([]))
  end
end
