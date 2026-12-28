require "test_helper"

class Twda::ImporterTest < ActiveSupport::TestCase
  TWDA_TABLES = %w[twda_countries twda_events twda_decks twda_deck_cards twda_archetype_disciplines].freeze
  UUID = "0bbf344e-f63e-41bf-9b74-0fc82e91ae61".freeze
  LINE_FIELDS = %w[external_card_id kind count printed_name suffix unicity_suffix card_types comment].freeze

  def sample = JSON.parse(file_fixture("twda_sample.json").read)

  # Writes the data to a temp file kept until the test ends and imports it.
  def import(data = sample)
    file = Tempfile.new([ "twda", ".json" ])
    file.write(JSON.generate(data))
    file.flush
    (@files ||= []) << file
    Twda::Importer.new(file.path).call
  end

  def snapshot
    TWDA_TABLES.index_with { |table| ActiveRecord::Base.connection.select_rows("SELECT * FROM #{table} ORDER BY id") }
  end

  def deck(external_id) = Twda::Deck.find_by!(external_id:)

  def crypt_card(id, name, clans: [], disciplines: {})
    card = Card.create!(id:, kind: "crypt", name:, card_type: "Vampire")
    clans.each { CardClan.create!(card:, clan: Clan.find_or_create_by!(name: _1)) }
    disciplines.each do |abbrev, level|
      discipline = Discipline.find_or_create_by!(abbrev:) { _1.name = "Discipline #{abbrev}" }
      CardDiscipline.create!(card:, discipline:, level:)
    end
    card
  end

  def library_card(id, name) = Card.create!(id:, kind: "library", name:, card_type: "Master")

  def assert_success(result)
    assert result.success?, result.errors.map(&:to_h).inspect
  end

  # --- TWDA-01 ---------------------------------------------------------------

  test "the sample keeps deck, event, country and score metadata as in the source (TWDA-01)" do
    assert_success import

    royal = deck("10122")
    assert_equal [ "Royal with Cheese", "Vincent Ripoll", "", 0 ], [ royal.name, royal.player, royal.author, royal.raven ]
    assert_equal [ nil, nil, nil, nil ], [ royal.score_round_gw, royal.score_round_vp, royal.score_finals_vp, royal.score_win ]
    event = royal.event
    assert_equal [ "Coupe de Paris 2022", Date.new(2022, 3, 19), nil, "Paris, France", "Standard", false, true, 18, 3,
                   "https://www.vekn.net/event-calendar/event/10122" ],
                 event.attributes.values_at(*%w[name date end_date place format online finals players_count rounds url])
    assert_equal [ "FR", "France", "EU", "🇫🇷" ], event.country.attributes.values_at(*%w[code name continent flag])

    uuid = deck(UUID)
    assert_equal [ 1, BigDecimal("3.0"), BigDecimal("1.0"), true ],
                 [ uuid.score_round_gw, uuid.score_round_vp, uuid.score_finals_vp, uuid.score_win ]
    assert_equal "PH", uuid.event.country.code
    assert_nil deck("10008").event.country
  end

  test "deck comments and every line field are preserved in source order (TWDA-01, TWDA-06)" do
    assert_success import
    source = sample

    assert_equal source["10073"]["comment"], deck("10073").comment
    assert_predicate deck("10073").comment, :present?

    expected = source["10109"]["cards"].map do |line|
      [ line["id"], line["kind"].downcase, line["count"], line["printed_name"], line["suffix"], line["unicity_suffix"],
        line["types"].join("/"), line["comment"] ]
    end
    assert_equal expected, deck("10109").deck_cards.map { _1.attributes.values_at(*LINE_FIELDS) }
    assert_includes expected.map(&:last), source["10109"]["cards"].find { _1["id"] == 100374 }["comment"]
    assert_predicate source["10109"]["cards"].find { _1["id"] == 100374 }["comment"], :present?
  end

  # --- TWDA-04 ---------------------------------------------------------------

  test "the result counts decks, events, countries, lines, resolved, unresolved and removed (TWDA-04)" do
    library_card(100001, ".44 Magnum")

    result = import

    assert_success result
    assert_equal({ decks: 8, events: 8, countries: 4, lines: 312, resolved: 2, unresolved: 310, removed: 0 }, result.counts)
    assert_equal [ 8, 8, 4, 312 ], [ Twda::Deck.count, Twda::Event.count, Twda::Country.count, Twda::DeckCard.count ]
  end

  # --- TWDA-03 ---------------------------------------------------------------

  test "a second identical import keeps counts and the IDs of events, decks and countries (TWDA-03)" do
    assert_success import
    ids = [ Twda::Event.pluck(:identity_key, :id).sort, Twda::Deck.pluck(:external_id, :id).sort, Twda::Country.pluck(:code, :id).sort ]

    result = import

    assert_success result
    assert_equal ids, [ Twda::Event.pluck(:identity_key, :id).sort, Twda::Deck.pluck(:external_id, :id).sort, Twda::Country.pluck(:code, :id).sort ]
    assert_equal 312, Twda::DeckCard.count
    assert_equal 1, Twda::DeckCard.where(twda_deck_id: deck("10009").id, external_card_id: 201393).count
    assert_equal 0, result.counts[:removed]
  end

  test "a reimport updates values that changed in the source (TWDA-03)" do
    assert_success import
    id = deck("10009").id
    data = sample
    data["10009"]["name"] = "4 Tupdog revisado"
    data[UUID]["score"] = { "round_gw" => 3, "round_vp" => 9.5, "finals_vp" => 2.0, "win" => false }
    data["10009"]["cards"].find { _1["id"] == 201393 }["count"] = 20

    assert_success import(data)

    assert_equal [ id, "4 Tupdog revisado" ], [ deck("10009").id, deck("10009").name ]
    uuid = deck(UUID)
    assert_equal [ 3, BigDecimal("9.5"), BigDecimal("2.0"), false ],
                 [ uuid.score_round_gw, uuid.score_round_vp, uuid.score_finals_vp, uuid.score_win ]
    assert_equal 20, Twda::DeckCard.find_by!(twda_deck_id: id, external_card_id: 201393).count
  end

  test "a deck that left the source is pruned with its lines, and orphan events and countries go too (TWDA-03)" do
    assert_success import
    royal_id = deck("10122").id
    data = sample
    data.delete("10122")

    result = import(data)

    assert_success result
    assert_equal 1, result.counts[:removed]
    assert_not Twda::Deck.exists?(royal_id)
    assert_equal 0, Twda::DeckCard.where(twda_deck_id: royal_id).count
    assert_not Twda::Event.exists?(name: "Coupe de Paris 2022")
    assert_not Twda::Country.exists?(code: "FR")
    assert_equal %w[ES PH US], Twda::Country.order(:code).pluck(:code)
    assert_equal 7, Twda::Deck.count
  end

  # --- USA-19 ----------------------------------------------------------------

  test "pruning the source deck of a copy keeps the origin snapshot and nulls only the reference (USA-19)" do
    assert_success import
    origins = %w[10122 10009].map do |external_id|
      source = deck(external_id)
      ::Deck::TwdaOrigin.create!(deck: users(:one).decks.create!(name: "Copy #{external_id}"), twda_deck: source,
                                 twda_external_id: external_id, twda_name: source.display_name,
                                 unrecognized_cards: 2, unrecognized_copies: 3)
    end
    pruned, kept = origins
    snapshot_fields = %w[deck_id twda_external_id twda_name unrecognized_cards unrecognized_copies]
    before = pruned.reload.attributes.values_at(*snapshot_fields)
    kept_source_id = kept.twda_deck_id
    data = sample
    data.delete("10122")

    result = import(data)

    assert_success result
    assert_equal 1, result.counts[:removed]
    assert_nil pruned.reload.twda_deck_id
    assert_equal before, pruned.attributes.values_at(*snapshot_fields)
    assert_equal kept_source_id, kept.reload.twda_deck_id
    assert_not_nil kept_source_id
  end

  # --- TWDA-06 / TWDA-07 -------------------------------------------------------

  test "a line links to the card only when the VEKN ID exists with the same kind (TWDA-06, TWDA-07)" do
    library_card(100001, ".44 Magnum")
    crypt_card(201393, "Tupdog")
    library_card(201222, "Not a vampire") # the source says Crypt (Saiz)

    result = import

    assert_success result
    assert_equal [ 100001, 100001 ], Twda::DeckCard.where(external_card_id: 100001).pluck(:card_id)
    assert_equal 201393, Twda::DeckCard.find_by!(external_card_id: 201393).card_id
    saiz = Twda::DeckCard.find_by!(external_card_id: 201222)
    assert_nil saiz.card_id
    assert_equal [ "Saiz", "G3", 1 ], [ saiz.printed_name, saiz.suffix, saiz.count ]
    assert_nil Twda::DeckCard.find_by!(external_card_id: 201663).card_id

    mismatch = result.warnings.find { _1.key == :kind_mismatch }
    assert_equal({ key: :kind_mismatch, deck_id: nil, card_id: 201222, field: nil, value: "Saiz", count: 1 }, mismatch.to_h)
    missing = result.warnings.find { _1.key == :card_missing && _1.card_id == 201663 }
    assert_equal [ "Abaddon", Twda::DeckCard.where(external_card_id: 201663).count ], [ missing.value, missing.count ]
    assert_not result.warnings.any? { _1.card_id.in?([ 100001, 201393 ]) }
  end

  test "every distinct unresolved card ID is in the result, ordered by ID, even past 50 (TWDA-07)" do
    library_card(100001, ".44 Magnum")
    lines = sample.values.flat_map { _1["cards"] }
    unresolved_ids = lines.map { _1["id"] }.uniq.sort - [ 100001 ]

    result = import

    warnings = result.warnings.select { _1.key == :card_missing }
    assert_operator unresolved_ids.size, :>, 60
    assert_equal unresolved_ids, warnings.map(&:card_id)
    assert_equal lines.count { _1["id"] != 100001 }, warnings.sum(&:count)
  end

  # --- TWDA-02 ---------------------------------------------------------------

  test "an invalid file leaves the published TWDA data identical (TWDA-02)" do
    assert_success import
    before = snapshot
    data = sample
    data["10009"].delete("cards")

    result = import(data)

    assert_not result.success?
    assert_equal [ :missing_field ], result.errors.map(&:key)
    assert_equal({}, result.counts)
    assert_equal before, snapshot
  end

  test "an exception after the upserts rolls everything back (TWDA-02)" do
    assert_success import
    before = snapshot
    data = sample
    data.delete("10122")
    data["10009"]["name"] = "Changed"
    file = Tempfile.new([ "twda", ".json" ])
    file.write(JSON.generate(data))
    file.flush
    importer = Twda::Importer.new(file.path)
    importer.define_singleton_method(:prune_orphans) { raise "boom after upserts" }

    error = assert_raises(RuntimeError) { importer.call }
    assert_equal "boom after upserts", error.message
    assert_equal before, snapshot
  ensure
    file&.close!
  end

  # The lock is taken by another connection before the import; within the test
  # transaction an xact-level lock would be held until the test ends.
  test "an import while another connection holds the catalog lock fails and changes nothing" do
    config = ActiveRecord::Base.connection_db_config.configuration_hash
    other = PG.connect(dbname: config[:database], host: config[:host], user: config[:username],
                       password: config[:password], port: config[:port])
    assert_equal "t", other.exec("SELECT pg_try_advisory_lock(#{Catalog::Importer::LOCK_KEY})").getvalue(0, 0)

    result = import

    assert_not result.success?
    assert_equal [ :import_in_progress ], result.errors.map(&:key)
    assert_equal TWDA_TABLES.index_with { [] }, snapshot
  ensure
    other&.close
  end

  # --- TWDA-19 ---------------------------------------------------------------

  test "the stored archetype reflects the catalog clans and disciplines of either level (TWDA-19)" do
    crypt_card(201393, "Tupdog", clans: [ "Gangrel" ], disciplines: { "ANI" => "superior", "pro" => "inferior" })
    crypt_card(200767, "Keith Moody", clans: [ "Brujah" ], disciplines: { "pot" => "superior" })

    assert_success import

    tupdog = deck("10009")
    assert_equal [ "Gangrel", "Gangrel (ANI pro)" ], [ tupdog.archetype_clan, tupdog.archetype_label ]
    assert_equal %w[ANI pro], tupdog.archetype_disciplines.pluck(:discipline_abbrev).sort_by(&:downcase)
    assert_equal [ nil, nil ], [ deck("10122").archetype_clan, deck("10122").archetype_label ]
    assert_equal 0, deck("10122").archetype_disciplines.count
  end

  test "a new import after a card changes clan recalculates the archetype (TWDA-19)" do
    tupdog = crypt_card(201393, "Tupdog", clans: [ "Gangrel" ], disciplines: { "ani" => "superior" })
    assert_success import
    assert_equal "Gangrel (ani)", deck("10009").archetype_label

    CardClan.where(card: tupdog).update_all(clan_id: Clan.create!(name: "Brujah").id)
    CardDiscipline.where(card: tupdog).delete_all

    assert_success import

    assert_equal [ "Brujah", "Brujah" ], [ deck("10009").archetype_clan, deck("10009").archetype_label ]
    assert_equal 0, deck("10009").archetype_disciplines.count
  end

  # --- strategy category ---------------------------------------------------------

  # Deck 10009 keeps its crypt and gets a fully resolved library: `bleed` copies
  # of a bleed action and `filler` copies of a card no signal matches.
  def strategy_sample(bleed: 20, filler: 20)
    Card.find_or_create_by!(id: 900_001) { _1.assign_attributes(kind: "library", name: "Bleeder", card_type: "Action", text: "+1 bleed.") }
    Card.find_or_create_by!(id: 900_002) { _1.assign_attributes(kind: "library", name: "Filler", card_type: "Master", text: "") }
    data = sample
    crypt = data["10009"]["cards"].select { _1["kind"] == "Crypt" }
    data["10009"]["cards"] = crypt + [ [ 900_001, "Bleeder", bleed, "Action" ], [ 900_002, "Filler", filler, "Master" ] ].map do |id, name, count, type|
      { "id" => id, "printed_name" => name, "unicity_suffix" => "", "suffix" => "", "count" => count, "kind" => "Library",
        "types" => [ type ], "comment" => "" }
    end
    data
  end

  test "STRAT-05 importing the same data twice keeps every automatic category and the deck count" do
    reset_strategy_config!
    data = strategy_sample
    assert_success import(data)
    first = Twda::Deck.order(:external_id).pluck(:external_id, :auto_strategy_id)

    assert_success import(data)

    assert_equal first, Twda::Deck.order(:external_id).pluck(:external_id, :auto_strategy_id)
    assert_equal 8, Twda::Deck.count
    assert_equal strategy("bleed").id, deck("10009").auto_strategy_id
  end

  test "STRAT-08 every successful import recomputes the automatic category of existing decks from the current catalog" do
    reset_strategy_config!
    data = strategy_sample
    assert_success import(data)
    id = deck("10009").id
    assert_equal strategy("bleed"), deck("10009").auto_strategy

    Card.find(900_001).update!(card_type: "Political Action", text: "")
    assert_success import(data)

    assert_equal [ id, strategy("vote") ], [ deck("10009").id, deck("10009").auto_strategy ]
    assert_equal [ nil ], Twda::Deck.where.not(external_id: "10009").distinct.pluck(:auto_strategy_id)
  end

  test "STRAT-04 classifying keeps the archetype label, clan, tags and the exact archetype filter" do
    reset_strategy_config!
    crypt_card(201393, "Tupdog", clans: [ "Gangrel" ], disciplines: { "ANI" => "superior" })
    data = strategy_sample
    archetype = -> { [ deck("10009").archetype_clan, deck("10009").archetype_label, deck("10009").archetype_disciplines.pluck(:discipline_abbrev) ] }
    filtered = -> { Twda::DeckSearch.new("archetype" => "Gangrel (ANI)").results.records.map(&:external_id) }
    Strategy.update_all(active: false)
    assert_success import(data)
    before = [ archetype.call, filtered.call ]
    assert_nil deck("10009").auto_strategy_id

    Strategy.update_all(active: true)
    assert_success import(data)

    assert_equal strategy("bleed").id, deck("10009").auto_strategy_id
    assert_equal [ [ "Gangrel", "Gangrel (ANI)", [ "ANI" ] ], [ "10009" ] ], before
    assert_equal before, [ archetype.call, filtered.call ]
  end

  test "STRAT-33 the import compares a card's banned year with the deck's event year" do
    reset_strategy_config!
    data = strategy_sample # deck 10009 is from 2021-12-19
    Banlist::Entry.delete_all
    ban!(Card.find(900_002), 2021)
    assert_success import(data)
    assert_equal strategy("bleed"), deck("10009").auto_strategy

    Banlist::Entry.delete_all
    ban!(Card.find(900_002), 2020)
    assert_success import(data)
    assert_nil deck("10009").auto_strategy_id
  end

  test "STRAT-22 a rejected, locked out or failing import keeps the stored automatic categories" do
    reset_strategy_config!
    data = strategy_sample
    assert_success import(data)
    before = Twda::Deck.order(:external_id).pluck(:external_id, :auto_strategy_id)
    assert_includes before, [ "10009", strategy("bleed").id ]
    Card.find(900_001).update!(card_type: "Political Action", text: "")

    invalid = strategy_sample.tap { _1["10009"].delete("cards") }
    assert_not import(invalid).success?
    assert_equal before, Twda::Deck.order(:external_id).pluck(:external_id, :auto_strategy_id)

    file = Tempfile.new([ "twda", ".json" ])
    file.write(JSON.generate(data))
    file.flush
    importer = Twda::Importer.new(file.path)
    failing = Object.new.tap { |classification| classification.define_singleton_method(:call) { |**| raise "classifier boom" } }
    importer.define_singleton_method(:load_catalog) { super().merge(strategy: failing) }
    assert_equal "classifier boom", assert_raises(RuntimeError) { importer.call }.message
    assert_equal before, Twda::Deck.order(:external_id).pluck(:external_id, :auto_strategy_id)
  ensure
    file&.close!
  end

  # The lock is taken by another connection before any import of this test
  # (an import here would hold the xact-level lock until the test ends).
  test "STRAT-22 an import while another connection holds the lock keeps the stored automatic categories" do
    reset_strategy_config!
    config = ActiveRecord::Base.connection_db_config.configuration_hash
    other = PG.connect(dbname: config[:database], host: config[:host], user: config[:username],
                       password: config[:password], port: config[:port])
    assert_equal "t", other.exec("SELECT pg_try_advisory_lock(#{Catalog::Importer::LOCK_KEY})").getvalue(0, 0)
    event = Twda::Event.create!(identity_key: "kept", name: "Kept", date: Date.new(2021, 12, 19))
    Twda::Deck.create!(external_id: "10009", event:, name: "4 Tupdog", auto_strategy: strategy("wall"))

    result = import(strategy_sample)

    assert_equal [ :import_in_progress ], result.errors.map(&:key)
    assert_equal [ [ "10009", strategy("wall").id ] ], Twda::Deck.pluck(:external_id, :auto_strategy_id)
  ensure
    other&.close
  end

  # --- corrections across imports ---------------------------------------------------

  test "FMT-28 without a banlist the TWDA import fails with an explicit error and writes nothing" do
    Banlist.delete_all
    before = snapshot

    result = import

    assert_not result.success?
    assert_equal [ :banlist_missing ], result.errors.map(&:key)
    assert_includes result.messages.join(" "), "não há lista de banidas carregada"
    assert_equal before, snapshot
  end

  def correction_state
    [ Twda::StrategyCorrection.pluck(:external_id, :strategy_id),
      Strategy::CorrectionAudit.order(:id).pluck(:twda_external_id, :action, :prior_automatic, :prior_effective, :resulting_effective) ]
  end

  test "STRAT-09 a reimport refreshes the automatic category and keeps the admin correction effective" do
    reset_strategy_config!
    data = strategy_sample
    assert_success import(data)
    Strategy::Correction.set!(deck("10009"), "wall", actor: users(:one))
    Card.find(900_001).update!(card_type: "Political Action", text: "")

    assert_success import(data)

    tupdog = deck("10009")
    assert_equal [ strategy("vote"), strategy("wall"), true ], [ tupdog.auto_strategy, tupdog.effective_strategy, tupdog.strategy_corrected? ]
  end

  test "STRAT-05 reimporting a corrected deck keeps one correction and the same audit history" do
    reset_strategy_config!
    data = strategy_sample
    assert_success import(data)
    Strategy::Correction.set!(deck("10009"), "wall", actor: users(:one))
    before = correction_state

    assert_success import(data)
    assert_success import(data)

    assert_equal before, correction_state
    assert_equal 1, Twda::StrategyCorrection.count
    assert_equal 1, Strategy::CorrectionAudit.count
  end

  test "STRAT-12 a corrected deck that leaves the source and returns gets its correction and history back" do
    reset_strategy_config!
    data = strategy_sample
    assert_success import(data)
    Strategy::Correction.set!(deck("10009"), "none", actor: users(:one))
    Strategy::Correction.set!(deck("10009"), "rush", actor: users(:one))
    before = correction_state
    without = strategy_sample.tap { _1.delete("10009") }

    assert_success import(without)
    assert_not Twda::Deck.exists?(external_id: "10009")
    assert_equal before, correction_state

    assert_success import(data)
    returned = Twda::Deck.with_effective_strategy.find_by!(external_id: "10009")
    assert_equal [ strategy("rush").id, true, strategy("bleed").id ],
                 [ returned.effective_strategy_id, returned.strategy_corrected?, returned.auto_strategy_id ]
    assert_equal before, correction_state
  end

  test "STRAT-22 a rejected or failing import keeps the stored correction and audit history" do
    reset_strategy_config!
    data = strategy_sample
    assert_success import(data)
    Strategy::Correction.set!(deck("10009"), "vote", actor: users(:one))
    before = [ correction_state, deck("10009").auto_strategy_id ]
    Card.find(900_001).update!(card_type: "Combat", text: "")

    assert_not import(strategy_sample.tap { _1["10009"].delete("cards") }).success?
    assert_equal before, [ correction_state, deck("10009").auto_strategy_id ]

    file = Tempfile.new([ "twda", ".json" ])
    file.write(JSON.generate(data.tap { _1.delete("10009") }))
    file.flush
    importer = Twda::Importer.new(file.path)
    importer.define_singleton_method(:prune_orphans) { raise "boom after the deck was pruned" }
    assert_raises(RuntimeError) { importer.call }
    assert_equal before, [ correction_state, deck("10009").auto_strategy_id ]
  ensure
    file&.close!
  end

  test "STRAT-22 an import locked out by another connection keeps the stored correction and audit history" do
    reset_strategy_config!
    config = ActiveRecord::Base.connection_db_config.configuration_hash
    other = PG.connect(dbname: config[:database], host: config[:host], user: config[:username],
                       password: config[:password], port: config[:port])
    assert_equal "t", other.exec("SELECT pg_try_advisory_lock(#{Catalog::Importer::LOCK_KEY})").getvalue(0, 0)
    event = Twda::Event.create!(identity_key: "kept", name: "Kept", date: Date.new(2021, 12, 19))
    kept = Twda::Deck.create!(external_id: "10009", event:, name: "4 Tupdog", auto_strategy: strategy("wall"))
    Strategy::Correction.set!(kept, "vote", actor: users(:one))
    before = correction_state

    assert_equal [ :import_in_progress ], import(strategy_sample).errors.map(&:key)

    assert_equal before, correction_state
    assert_equal [ [ "10009", strategy("wall").id ] ], Twda::Deck.pluck(:external_id, :auto_strategy_id)
  ensure
    other&.close
  end

  test "STRAT-29 changed parameters reach existing decks only on the next successful import, corrections preserved" do
    reset_strategy_config!
    data = strategy_sample
    assert_success import(data)
    assert_success import(strategy_sample.tap { _1["10122"]["cards"] = data["10009"]["cards"] })
    Strategy::Correction.set!(deck("10122"), "vote", actor: users(:one))
    assert_equal [ strategy("bleed").id ] * 2, [ deck("10009"), deck("10122") ].map(&:auto_strategy_id)

    strategy("bleed").update!(min_points: 25)
    assert_equal [ strategy("bleed").id ] * 2, [ deck("10009"), deck("10122") ].map(&:auto_strategy_id)

    assert_success import(strategy_sample.tap { _1["10122"]["cards"] = data["10009"]["cards"] })
    assert_equal [ nil, nil ], [ deck("10009"), deck("10122") ].map(&:auto_strategy_id)
    assert_equal [ nil, strategy("vote") ], [ deck("10009"), deck("10122") ].map(&:effective_strategy)
  end

  # --- performance -------------------------------------------------------------

  test "the number of SQL statements does not grow with the number of decks" do
    count_queries = lambda do |data|
      count = 0
      counter = ->(*, payload) { count += 1 unless payload[:name].in?([ "SCHEMA", "TRANSACTION" ]) }
      ActiveSupport::Notifications.subscribed(counter, "sql.active_record") { assert_success import(data) }
      count
    end
    doubled = sample.flat_map { |id, value| [ [ id, value ], [ "copy-#{id}", value.merge("id" => "copy-#{id}") ] ] }.to_h

    eight = count_queries.call(sample)
    Twda::Deck.delete_all
    Twda::Event.delete_all
    Twda::Country.delete_all
    sixteen = count_queries.call(doubled)

    assert_equal 16, Twda::Deck.count
    assert_operator eight, :>, 0
    assert_equal eight, sixteen
  end

  # --- Provenance (I1) --------------------------------------------------------

  def provenance(external_id)
    deck(external_id).attributes.values_at(*%w[source_id content_hash collected_at version])
  end

  test "SRC-02 a TWDA deck stores source, external ID, hash, collection date, language and version" do
    freeze_time
    assert_success import

    royal = deck("10122")
    assert_equal [ Source.fetch("krcg_twda").id, "10122", "en", 1, Time.current ],
                 royal.attributes.values_at(*%w[source_id external_id language version collected_at])
    assert_match(/\A\h{64}\z/, royal.content_hash)
    assert_equal "krcg_twda", royal.source.slug
  end

  test "SRC-05 a TWDA deck version changes only when the deck content changes" do
    travel_to(Time.utc(2026, 1, 1)) { assert_success import }
    same = provenance("10122")
    changed_hash = deck("10073").content_hash

    travel_to(Time.utc(2026, 2, 1)) { assert_success import }
    assert_equal same, provenance("10122")
    assert_equal [ 1, changed_hash ], [ deck("10073").version, deck("10073").content_hash ]

    data = sample
    data["10073"]["cards"].first["count"] += 1
    travel_to(Time.utc(2026, 3, 1)) { assert_success import(data) }

    assert_equal same, provenance("10122")
    assert_equal [ 2, Time.utc(2026, 3, 1) ], deck("10073").attributes.values_at("version", "collected_at")
    assert_not_equal changed_hash, deck("10073").content_hash
  end

  test "SRC-05 a catalog change alone does not create a new TWDA deck version" do
    assert_success import
    before = provenance("10122")
    line = sample["10122"]["cards"].find { _1["kind"] == "Crypt" }
    crypt_card(line["id"], "Now In Catalog", clans: [ "Toreador" ])

    assert_success import

    assert deck("10122").deck_cards.exists?(card_id: line["id"])
    assert_equal before, provenance("10122")
  end

  test "SRC-08 a rejected twda.json leaves the published decks and their provenance unchanged" do
    assert_success import
    before = snapshot
    sources = Source.order(:id).map(&:attributes)
    data = sample
    data["10122"]["name"] = "Changed"
    data["10073"].delete("event")

    assert_not import(data).success?
    assert_equal before, snapshot
    assert_equal sources, Source.order(:id).map(&:attributes)
  end

  # --- Partial file guard (I1) ------------------------------------------------

  def decks(size, prefix = "d")
    base = sample.values
    (0...size).to_h { |i| [ "#{prefix}#{i}", base[i % base.size].merge("id" => "#{prefix}#{i}") ] }
  end

  def with_max_deck_drop(value)
    previous = Rails.configuration.x.sources.twda_max_deck_drop
    Rails.configuration.x.sources.twda_max_deck_drop = value
    yield
  ensure
    Rails.configuration.x.sources.twda_max_deck_drop = previous
  end

  test "SRC-15 losing exactly 1% of the published decks passes" do
    with_max_deck_drop(0.01) do
      assert_success import(decks(100))

      assert_success import(decks(99))
      assert_equal 99, Twda::Deck.count
    end
  end

  test "SRC-15 losing more than 1% rejects the file with both counts and keeps the published decks" do
    with_max_deck_drop(0.01) do
      assert_success import(decks(100))
      before = snapshot

      result = import(decks(98))

      assert_not result.success?
      assert_equal [ :too_many_decks_missing ], result.errors.map(&:key)
      assert_includes result.messages.join("\n"), "98 decks no arquivo, 100 publicados"
      assert_equal before, snapshot
    end
  end

  test "SRC-15 compares totals, not identities" do
    with_max_deck_drop(0.01) do
      assert_success import(decks(8))

      assert_success import(decks(8, "other"))
    end
  end

  # --- signal timeout ----------------------------------------------------------

  # The first deck of the file is Bleed only through card A; the second holds
  # card B, a political action on whose text the bleed signal times out.
  def timeout_sample
    Card.create!(id: 900_011, kind: "library", name: "Card A", card_type: "Action", text: "+1 bleed.")
    Card.create!(id: 900_012, kind: "library", name: "Card B", card_type: "Political Action", text: "bleed slow-b referendum slow-r")
    Card.create!(id: 900_013, kind: "library", name: "Plain", card_type: "Master", text: "")
    data = sample
    first, second = data.keys.sort.first(2)
    { first => [ 900_011, "Card A", "Action" ], second => [ 900_012, "Card B", "Political Action" ] }.each do |key, (id, name, type)|
      crypt = data[key]["cards"].select { _1["kind"] == "Crypt" }
      data[key]["cards"] = crypt + [ [ id, name, type ], [ 900_013, "Plain", "Master" ] ].map do |card_id, printed_name, card_type|
        { "id" => card_id, "printed_name" => printed_name, "unicity_suffix" => "", "suffix" => "", "count" => 20,
          "kind" => "Library", "types" => [ card_type ], "comment" => "" }
      end
    end
    data
  end

  test "SRC-23 drops a timed out signal from the whole import and records a warning naming it" do
    reset_strategy_config!
    data = timeout_sample
    first, second = data.keys.sort.first(2)
    assert_success import(data)
    assert_equal strategy("bleed"), deck(first).auto_strategy

    result = with_timing_out_signals("bleed" => "slow-b") { import(data) }

    assert_success result
    assert_nil deck(first).auto_strategy, "a deck classified before the timeout is classified again without the signal"
    assert_equal strategy("vote"), deck(second).auto_strategy, "the other signals still count"
    warnings = result.warnings.select { _1.key == :signal_timeout }
    assert_equal [ "Bleed: bleed" ], warnings.map(&:value)
    assert_includes result.full_messages, "Aviso: o sinal Bleed: bleed excedeu o tempo limite e foi ignorado nesta importação"
  end

  test "SRC-23 records one warning for each signal that times out" do
    reset_strategy_config!

    result = with_timing_out_signals("bleed" => "slow-b", "referendum" => "slow-r") { import(timeout_sample) }

    assert_success result
    assert_equal [ "Bleed: bleed", "Vote: referendum" ], result.warnings.select { _1.key == :signal_timeout }.map(&:value).sort
  end
end
