require "test_helper"

class Catalog::ImporterTest < ActiveSupport::TestCase
  CATALOG_TABLES = %w[
    card_sets cards clans card_types artists disciplines card_clans card_card_types card_artists
    card_disciplines card_discipline_requirements card_attributes printings printing_segments
    precons precon_cards
  ].freeze

  # Every row of every catalog table, timestamps included.
  def catalog_snapshot
    CATALOG_TABLES.index_with { |table| ActiveRecord::Base.connection.select_rows("SELECT * FROM #{table} ORDER BY id") }
  end

  def printing_ids
    Printing.joins(:card_set).pluck(:card_id, "card_sets.abbrev", :id).to_h { |card_id, abbrev, id| [ [ card_id, abbrev ], id ] }
  end

  test "valid import publishes the fixture counts" do
    result = import_catalog_fixture

    assert result.success?, result.errors.inspect
    assert_equal({ crypt: 6, library: 6, sets: 22, printings: 29 }, result.counts)
    assert_equal 6, Card.crypt.count
    assert_equal 6, Card.library.count
    assert_equal 22, CardSet.count
    assert_equal 29, Printing.count
    assert_equal [ :unlisted_v5_segment, :unmapped_set ], result.warnings.map(&:key).sort
  end

  test "imported relations match the source (CAT-01, CAT-02, CAT-03)" do
    import_catalog_fixture

    celeste = Card.find(200002)
    assert_equal "Céleste Ancien", celeste.name
    assert_equal [ "Toreador" ], celeste.clans.map(&:name)
    assert_equal [ [ "ani", "inferior" ], [ "aus", "superior" ], [ "cel", "inferior" ], [ "pre", "superior" ] ],
                 celeste.card_disciplines.joins(:discipline).order("disciplines.abbrev").pluck("disciplines.abbrev", :level)
    assert_equal [ "Ken Meyer, Jr.", "Other Artist" ], celeste.card_artists.includes(:artist).map { _1.artist.name }
    assert_equal [ [ "sect", "camarilla" ], [ "title", "prince" ], [ "trait", "advanced" ] ],
                 celeste.card_attributes.order(:id).pluck(:category, :value)

    abbot = Card.find(100002)
    assert_equal "sabbat", abbot.requirement
    assert_equal [ [ 1, "pot" ], [ 1, "pre" ] ],
                 abbot.card_discipline_requirements.joins(:discipline).order("disciplines.abbrev").pluck(:group, "disciplines.abbrev")

    kot = Card.find(200001).printings.joins(:card_set).find_by!(card_sets: { abbrev: "KoT" })
    assert_equal [ [ 1, "C", nil ], [ 2, "B", "2" ] ], kot.printing_segments.pluck(:position, :code, :quantity)
    assert_equal Date.new(2008, 11, 19), kot.card_set.release_date
    assert CardSet.find_by!(abbrev: "POD").derived
  end

  test "name_search and text_search are unaccented" do
    import_catalog_fixture

    assert_equal "Celeste Ancien", Card.find(200002).name_search
    assert_equal Card.find(100001).text, Card.find(100001).text_search
  end

  test "a second import of the same ZIP keeps counts and the IDs of cards and printings (CAT-04)" do
    path = build_catalog_zip
    Catalog::Importer.new(path).call
    card_ids = Card.order(:id).pluck(:id)
    before = printing_ids

    result = Catalog::Importer.new(path).call

    assert result.success?
    assert_equal({ crypt: 6, library: 6, sets: 22, printings: 29 }, result.counts)
    assert_equal card_ids, Card.order(:id).pluck(:id)
    assert_equal before, printing_ids
    assert_equal 29, PrintingSegment.distinct.count(:printing_id)
  end

  test "an import with one card removed and one changed reflects both and keeps the other printings" do
    import_catalog_fixture
    before = printing_ids

    crypt = catalog_fixture_entries["vtescrypt.csv"].lines.reject { _1.start_with?("\"200004\"") }.join
    lib = catalog_fixture_entries["vteslib.csv"].sub("\"Independent: +1 bleed.\"", "\"Independent: +2 bleed.\"")
                                                 .sub("\"Jyhad:U2\"", "\"Jyhad:U2, EK:C\"")
    result = import_catalog_fixture("vtescrypt.csv" => crypt, "vteslib.csv" => lib)

    assert result.success?, result.errors.inspect
    assert_not Card.exists?(200004)
    assert_equal "Independent: +2 bleed.", Card.find(100006).text
    after = printing_ids
    assert_equal before.except([ 200004, "NB" ], [ 200004, "V5C" ]), after.except([ 100006, "EK" ])
    assert after.key?([ 100006, "EK" ])
    assert_equal 5, Card.crypt.count
    assert_not CardAttribute.exists?(card_id: 200004)
  end

  def precon_contents
    Precon.includes(:card_set, :precon_cards).to_h do |precon|
      [ precon.slug, [ precon.card_set.abbrev, precon.code, precon.precon_cards.to_h { [ _1.card_id, _1.quantity ] } ] ]
    end
  end

  test "the load publishes the bundle/precon segments of the source with their cards and quantities (LRF-08, LRF-09)" do
    import_catalog_fixture

    contents = precon_contents
    assert_equal %w[anthology-larp ce-pto httb-psal kot-b nb2-pm sp-pos sv5-ppower v5-nbr v5-ph v5-pl v5-ptr v5-px
                    v5-sony v5a-pb v5c-pr], contents.keys.sort
    assert_equal [ "HttB", "PSal", { 200006 => 1, 100002 => 2 } ], contents["httb-psal"]
    assert_equal [ "KoT", "B", { 200001 => 2 } ], contents["kot-b"]
    assert_equal [ "V5C", "PR", { 200004 => 1, 100003 => 1 } ], contents["v5c-pr"]
    assert_equal "Heirs to the Blood · PSal", Precon.find_by!(slug: "httb-psal").label
  end

  test "a reimport keeps precon IDs and slugs, and follows cards that leave or change (LRF-09)" do
    import_catalog_fixture
    ids = Precon.pluck(:slug, :id).to_h

    assert import_catalog_fixture.success?
    assert_equal ids, Precon.pluck(:slug, :id).to_h
    assert_equal 17, PreconCard.count

    crypt = catalog_fixture_entries["vtescrypt.csv"].lines.reject { _1.start_with?("\"200004\"") }.join
    lib = catalog_fixture_entries["vteslib.csv"].sub("\"Anthology:LARP1, V5C:PR1, PROMO\"", "\"Anthology:LARP1, PROMO\"")
                                                 .sub("\"Jyhad:U2\"", "\"Jyhad:U2, CE:PTo½\"".b)
    result = import_catalog_fixture("vtescrypt.csv" => crypt, "vteslib.csv" => lib)

    assert result.success?, result.errors.inspect
    assert_includes result.warnings, Catalog::ImportError.new(key: :unpublished_precon, value: "CE:PTo")
    assert_not Precon.exists?(slug: "v5c-pr")
    assert_not Precon.exists?(slug: "ce-pto")
    assert_equal ids.except("v5c-pr", "ce-pto"), Precon.pluck(:slug, :id).to_h
  end

  test "an invalid ZIP leaves the previously imported catalog identical (CAT-05)" do
    import_catalog_fixture
    snapshot = catalog_snapshot

    missing = import_catalog_fixture("vtessets.csv" => nil)
    bad_header = import_catalog_fixture("vteslibmeta.csv" => "\"Id\",\"Name\"\n\"100002\",\"Abbot\"\n")
    bad_meta = import_catalog_fixture("vteslibmeta.csv" => catalog_fixture_entries["vteslibmeta.csv"] + "\"199999\",\"Ghost\",\"\"\n")

    assert_equal [ :missing_entry ], missing.errors.map(&:key)
    assert_equal [ :missing_column ], bad_header.errors.map(&:key)
    assert_equal [ Catalog::ImportError.new(key: :unknown_card, file: "vteslibmeta.csv", line: 7, card_id: 199999) ], bad_meta.errors
    [ missing, bad_header, bad_meta ].each { assert_not _1.success? }
    assert_equal snapshot, catalog_snapshot
  end

  test "an exception after the upserts rolls everything back" do
    import_catalog_fixture
    snapshot = catalog_snapshot

    crypt = catalog_fixture_entries["vtescrypt.csv"].lines.reject { _1.start_with?("\"200004\"") }.join
    importer = Catalog::Importer.new(build_catalog_zip("vtescrypt.csv" => crypt))
    importer.define_singleton_method(:recompute_search_columns) { raise "boom after upserts" }

    error = assert_raises(RuntimeError) { importer.call }
    assert_equal "boom after upserts", error.message
    assert_equal snapshot, catalog_snapshot
  end

  test "an import that would prune a collected printing fails and leaves catalog and collection intact (COL-06)" do
    import_catalog_fixture
    collected = Printing.find_by!(card_id: 200004, card_set: CardSet.find_by!(abbrev: "V5C"))
    CollectionItem.create!(user: users(:one), printing: collected, quantity: 2)
    snapshot = catalog_snapshot

    without_card = catalog_fixture_entries["vtescrypt.csv"].lines.reject { _1.start_with?("\"200004\"") }.join
    without_printing = catalog_fixture_entries["vtescrypt.csv"].sub("\"NB:C, V5C:PR1\"", "\"NB:C\"")

    { "card removed" => without_card, "printing removed from the card's set" => without_printing }.each do |label, crypt|
      result = import_catalog_fixture("vtescrypt.csv" => crypt)

      assert_not result.success?, label
      assert_equal [ :printing_in_collection ], result.errors.map(&:key), label
      assert_includes result.messages.join(" "), I18n.t("catalog.import.problems.printing_in_collection"), label
      assert Card.exists?(200004), label
      assert Printing.exists?(collected.id), label
      assert_equal [ [ collected.id, 2 ] ], CollectionItem.pluck(:printing_id, :quantity), label
      assert_equal snapshot, catalog_snapshot, label
    end
  end

  test "an import that prunes a printing nobody collects still succeeds (COL-06)" do
    import_catalog_fixture
    collected = Printing.find_by!(card_id: 200004, card_set: CardSet.find_by!(abbrev: "NB"))
    CollectionItem.create!(user: users(:one), printing: collected, quantity: 1)

    result = import_catalog_fixture("vtescrypt.csv" => catalog_fixture_entries["vtescrypt.csv"].sub("\"NB:C, V5C:PR1\"", "\"NB:C\""))

    assert result.success?, result.errors.inspect
    assert_not Printing.exists?(card_id: 200004, card_set: CardSet.find_by!(abbrev: "V5C"))
    assert Printing.exists?(collected.id)
    assert_equal 1, CollectionItem.count
  end

  test "an import that would prune a card held in a deck fails and leaves catalog, decks and collections intact (DECK-04)" do
    import_catalog_fixture
    held = Card.find(200004)
    line = DeckCard.create!(deck: Deck.create!(user: users(:one), name: "Held"), card: held, quantity: 3)
    collected = Printing.find_by!(card_id: 200004, card_set: CardSet.find_by!(abbrev: "NB"))
    CollectionItem.create!(user: users(:two), printing: collected, quantity: 2)
    snapshot = catalog_snapshot
    counts = [ Card.count, Printing.count, CardSet.count ]

    result = import_catalog_fixture("vtescrypt.csv" => catalog_fixture_entries["vtescrypt.csv"].lines.reject { _1.start_with?("\"200004\"") }.join)

    assert_not result.success?
    assert_equal [ :card_in_deck ], result.errors.map(&:key)
    assert_includes result.messages.join(" "), I18n.t("catalog.import.problems.card_in_deck")
    assert Card.exists?(200004)
    assert_equal [ [ line.id, 200004, 3 ] ], DeckCard.pluck(:id, :card_id, :quantity)
    assert_equal [ [ collected.id, 2 ] ], CollectionItem.pluck(:printing_id, :quantity)
    assert_equal counts, [ Card.count, Printing.count, CardSet.count ]
    assert_equal snapshot, catalog_snapshot
  end

  def without_sister_vigil
    { "vtescrypt.csv" => catalog_fixture_entries["vtescrypt.csv"].lines.reject { _1.start_with?("\"200004\"") }.join }
  end

  def twda_deck_with_line(card_id:, archetype_clan: nil, archetype_label: nil)
    event = Twda::Event.create!(identity_key: "e#{card_id}", name: "Evento", date: Date.new(2025, 11, 29))
    deck = Twda::Deck.create!(external_id: "d#{card_id}", event:, name: "Deck TWDA", archetype_clan:, archetype_label:)
    line = Twda::DeckCard.create!(deck:, card_id:, external_card_id: card_id, kind: "crypt", count: 2, position: 0,
                                  printed_name: "Sister Vigil", suffix: "(Adv)", comment: "nota")
    [ deck, line ]
  end

  test "pruning a card used only by a TWDA line succeeds and keeps the line snapshot (TWDA-08)" do
    import_catalog_fixture
    _, line = twda_deck_with_line(card_id: 200004)

    result = import_catalog_fixture(without_sister_vigil)

    assert result.success?, result.errors.inspect
    assert_not Card.exists?(200004)
    line.reload
    assert_nil line.card_id
    assert_equal [ 200004, "Sister Vigil", "(Adv)", "nota" ], line.attributes.values_at("external_card_id", "printed_name", "suffix", "comment")
    assert_not line.resolved?
  end

  test "a card also held in a user deck still fails with card_in_deck and the TWDA line is untouched (AD-010)" do
    import_catalog_fixture
    _, line = twda_deck_with_line(card_id: 200004)
    DeckCard.create!(deck: Deck.create!(user: users(:one), name: "Held"), card: Card.find(200004), quantity: 1)

    result = import_catalog_fixture(without_sister_vigil)

    assert_not result.success?
    assert_equal [ :card_in_deck ], result.errors.map(&:key)
    assert Card.exists?(200004)
    assert_equal 200004, line.reload.card_id
  end

  test "pruning the clan and disciplines a TWDA deck snapshot names succeeds and keeps the archetype (TWDA-08)" do
    import_catalog_fixture
    assert Clan.exists?(name: "Avenger")
    assert Discipline.exists?(abbrev: "jud")
    deck, = twda_deck_with_line(card_id: 200004, archetype_clan: "Avenger", archetype_label: "Avenger (def jud)")
    deck.archetype_disciplines.create!(discipline_abbrev: "jud")

    result = import_catalog_fixture(without_sister_vigil)

    assert result.success?, result.errors.inspect
    assert_not Clan.exists?(name: "Avenger")
    assert_not Discipline.exists?(abbrev: "jud")
    deck.reload
    assert_equal [ "Avenger", "Avenger (def jud)" ], [ deck.archetype_clan, deck.archetype_label ]
    assert_equal [ "jud" ], deck.archetype_disciplines.pluck(:discipline_abbrev)
  end

  test "a reimport of the unchanged fixture keeps a held card and its deck line (DECK-04)" do
    path = build_catalog_zip
    Catalog::Importer.new(path).call
    line = DeckCard.create!(deck: Deck.create!(user: users(:one), name: "Held"), card: Card.find(200004), quantity: 3)

    result = Catalog::Importer.new(path).call

    assert result.success?, result.errors.inspect
    assert_equal [ [ line.id, 200004, 3 ] ], DeckCard.pluck(:id, :card_id, :quantity)
  end

  test "an import that prunes a card in nobody's deck or collection still succeeds (DECK-04)" do
    import_catalog_fixture
    DeckCard.create!(deck: Deck.create!(user: users(:one), name: "Other card"), card: Card.find(200001), quantity: 1)

    result = import_catalog_fixture("vtescrypt.csv" => catalog_fixture_entries["vtescrypt.csv"].lines.reject { _1.start_with?("\"200004\"") }.join)

    assert result.success?, result.errors.inspect
    assert_not Card.exists?(200004)
    assert_equal [ 200001 ], DeckCard.pluck(:card_id)
  end

  # The lock is taken before any import here: within the test transaction an
  # import's xact-level lock would be held until the test ends.
  test "an import while another connection holds the lock fails and changes nothing" do
    Card.create!(id: 100099, kind: "library", name: "Previously Published", card_type: "Master")
    snapshot = catalog_snapshot
    config = ActiveRecord::Base.connection_db_config.configuration_hash
    other = PG.connect(dbname: config[:database], host: config[:host], user: config[:username],
                       password: config[:password], port: config[:port])
    assert_equal "t", other.exec("SELECT pg_try_advisory_lock(#{Catalog::Importer::LOCK_KEY})").getvalue(0, 0)

    result = import_catalog_fixture

    assert_not result.success?
    assert_equal [ :import_in_progress ], result.errors.map(&:key)
    assert_equal snapshot, catalog_snapshot
    assert_equal [ 100099 ], Card.pluck(:id)
  ensure
    other&.close
  end

  # --- Provenance (I1) --------------------------------------------------------

  def library_with(text)
    { "vteslib.csv" => catalog_fixture_entries["vteslib.csv"].sub("\"Independent: +1 bleed.\"", "\"#{text}\"") }
  end

  def version_rows
    CardVersion.order(:card_id, :version).map(&:attributes)
  end

  def printing_rows
    Printing.order(:id).map(&:attributes)
  end

  test "SRC-02 a card and a printing store source, external ID, hash, collection date, language and version" do
    freeze_time
    import_catalog_fixture

    version = CardVersion.find_by!(card_id: 100006)
    assert_equal [ "vekn_cards", "100006", "en", 1, true ],
                 [ version.source.slug, version.external_id, version.language, version.version, version.current ]
    assert_match(/\A\h{64}\z/, version.content_hash)
    assert_equal Time.current, version.collected_at
    assert_equal Card.find(100006).attributes.values_at(*%w[name aka card_type text flavor_text]),
                 version.attributes.values_at(*%w[name aka card_type text flavor_text])
    assert_equal Card.order(:id).pluck(:id), CardVersion.order(:card_id).pluck(:card_id)

    printing = Printing.joins(:card_set).find_by!(card_id: 200001, card_sets: { abbrev: "KoT" })
    assert_equal [ Source.fetch("vekn_cards").id, "200001:KoT", "en", 1, Time.current ],
                 printing.attributes.values_at(*%w[source_id external_id language version collected_at])
    assert_match(/\A\h{64}\z/, printing.content_hash)
  end

  test "SRC-03 keeps the previous text version and marks the new one as current" do
    travel_to(Time.utc(2026, 1, 1)) { import_catalog_fixture }
    first = CardVersion.find_by!(card_id: 100006).attributes

    travel_to(Time.utc(2026, 2, 1)) { assert import_catalog_fixture(library_with("Independent: +2 bleed.")).success? }

    old, new = CardVersion.where(card_id: 100006).order(:version).to_a
    assert_equal first.merge("current" => false), old.attributes
    assert_equal [ 2, true, "Independent: +2 bleed.", Time.utc(2026, 2, 1) ], [ new.version, new.current, new.text, new.collected_at ]
    assert_not_equal old.content_hash, new.content_hash
    assert_equal 13, CardVersion.count
  end

  test "SRC-03 a card imported before versioning keeps its old text as version 1" do
    import_catalog_fixture
    CardVersion.delete_all
    Card.where(id: 100006).update_all(updated_at: Time.utc(2025, 5, 5))

    assert import_catalog_fixture(library_with("Independent: +2 bleed.")).success?

    old, new = CardVersion.where(card_id: 100006).order(:version).to_a
    assert_equal [ 1, false, "Independent: +1 bleed.", Time.utc(2025, 5, 5), "vekn_cards", "100006" ],
                 [ old.version, old.current, old.text, old.collected_at, old.source.slug, old.external_id ]
    assert_equal [ 2, true, "Independent: +2 bleed." ], [ new.version, new.current, new.text ]
  end

  test "SRC-05 an identical reimport creates no new version" do
    travel_to(Time.utc(2026, 1, 1)) { import_catalog_fixture }
    versions = version_rows
    printings = printing_rows

    travel_to(Time.utc(2026, 2, 1)) { assert import_catalog_fixture.success? }

    assert_equal versions, version_rows
    assert_equal printings, printing_rows
  end

  test "SRC-05 an identical first import over unversioned cards creates only version 1" do
    import_catalog_fixture
    CardVersion.delete_all

    assert import_catalog_fixture.success?

    assert_equal [ [ 1, true ] ] * 12, CardVersion.pluck(:version, :current)
  end

  test "SRC-05 a printing version increments only when its content changes" do
    travel_to(Time.utc(2026, 1, 1)) { import_catalog_fixture }
    changed = Printing.joins(:card_set).find_by!(card_id: 200004, card_sets: { abbrev: "V5C" })
    same = Printing.joins(:card_set).find_by!(card_id: 200004, card_sets: { abbrev: "NB" })
    before = changed.content_hash
    crypt = catalog_fixture_entries["vtescrypt.csv"].sub("\"NB:C, V5C:PR1\"", "\"NB:C, V5C:PR2\"")

    travel_to(Time.utc(2026, 2, 1)) { assert import_catalog_fixture("vtescrypt.csv" => crypt).success? }

    assert_equal [ 2, Time.utc(2026, 2, 1) ], changed.reload.attributes.values_at("version", "collected_at")
    assert_not_equal before, changed.content_hash
    assert_equal [ 1, Time.utc(2026, 1, 1) ], same.reload.attributes.values_at("version", "collected_at")
  end

  test "SRC-08 a rejected ZIP leaves sources, versions and printings unchanged" do
    import_catalog_fixture
    versions = version_rows
    printings = printing_rows
    sources = Source.order(:id).map(&:attributes)

    result = import_catalog_fixture(library_with("Independent: +2 bleed.").merge("vtessets.csv" => nil))

    assert_not result.success?
    assert_equal versions, version_rows
    assert_equal printings, printing_rows
    assert_equal sources, Source.order(:id).map(&:attributes)
  end
end
