require "test_helper"

class Twda::SourceTest < ActiveSupport::TestCase
  SAMPLE_UUID = "0bbf344e-f63e-41bf-9b74-0fc82e91ae61".freeze

  def sample = JSON.parse(file_fixture("twda_sample.json").read)

  # Writes `content` (a String of bytes or any JSON-able value) to a temp file and reads it.
  def read_content(content)
    Tempfile.create([ "twda", ".json" ], binmode: true) do |file|
      file.write(content.is_a?(String) ? content : JSON.generate(content))
      file.flush
      Twda::Source.read(file.path)
    end
  end

  # Reads the sample after the block changed it in memory (the fixture is never edited).
  def read_mutated
    data = sample
    yield data
    read_content(data)
  end

  def error_keys(result) = result.errors.map(&:key)

  def error_for(result, key) = result.errors.find { _1.key == key }

  def assert_rejected(result, key, **fields)
    assert_not result.success?
    assert_nil result.dataset
    error = error_for(result, key)
    assert error, "expected #{key}, got #{result.errors.map(&:to_h).inspect}"
    fields.each { |field, value| assert_equal value, error.public_send(field), "#{key}.#{field}" }
  end

  def event_template(overrides = {})
    { "name" => "Evento", "date" => "2025-01-02", "end_date" => nil, "online" => false, "format" => "Standard",
      "players_count" => 10, "rounds" => 3, "finals" => true, "place" => "Lisboa", "country" => nil, "url" => "" }.merge(overrides)
  end

  # --- TWDA-01 -------------------------------------------------------------

  test "the sample produces 8 decks, 312 lines and the expected events and countries (TWDA-01)" do
    result = Twda::Source.read(file_fixture("twda_sample.json"))

    assert result.success?, result.errors.map(&:to_h).inspect
    dataset = result.dataset
    assert_equal 8, dataset.decks.size
    assert_equal 312, dataset.lines.values.sum(&:size)
    assert_equal 8, dataset.events.size
    assert_equal %w[ES FR PH US], dataset.countries.map { _1[:code] }
    assert_equal({ code: "PH", name: "Philippines", continent: "AS", flag: "🇵🇭" }, dataset.countries.find { _1[:code] == "PH" })
    assert_empty result.warnings
  end

  test "the sample preserves deck comment, line comment, diacritics and the online event (TWDA-01)" do
    dataset = Twda::Source.read(file_fixture("twda_sample.json")).dataset
    decks = dataset.decks.index_by { _1[:external_id] }

    assert_equal "Ministério da Safadeza [#0]", decks["10073"][:name]
    assert_equal sample["10012"]["comment"], decks["10012"][:comment]
    assert_predicate decks["10012"][:comment], :present?
    assert_includes dataset.lines.values.flatten.map { _1[:comment] }, "never played; may not be worth it"
    online = dataset.events[decks["10012"][:event_key]]
    assert_equal [ true, nil ], [ online[:online], online[:country_code] ]
    assert_equal "Sede de Vitae Part 27", online[:name]
    assert_equal Date.new(2021, 12, 20), online[:date]
  end

  test "deck, score and line normalization follows the source" do
    dataset = Twda::Source.read(file_fixture("twda_sample.json")).dataset
    deck = dataset.decks.find { _1[:external_id] == SAMPLE_UUID }

    assert_equal [ 1, 3.0, 1.0, true ], deck.values_at(:score_round_gw, :score_round_vp, :score_finals_vp, :score_win)
    assert_equal "Dante Gagelonia", deck[:player]
    lines = dataset.lines[SAMPLE_UUID]
    assert_equal (0...lines.size).to_a, lines.map { _1[:position] }
    assert_equal [ 100_866, "library", 1, "Guardian Angel", "Master" ],
                 lines.first.values_at(:external_card_id, :kind, :count, :printed_name, :card_types)
    assert_equal %w[crypt library], lines.map { _1[:kind] }.uniq.sort
  end

  test "types are joined by a slash" do
    result = read_mutated { |d| d["10008"]["cards"][0]["types"] = %w[Action Reaction] }

    assert_equal "Action/Reaction", result.dataset.lines["10008"].first[:card_types]
  end

  # --- TWDA-02: file-level rejections --------------------------------------

  test "a missing file is rejected" do
    assert_rejected Twda::Source.read("/nonexistent/twda.json"), :file_not_found, value: "/nonexistent/twda.json"
  end

  test "a file above MAX_BYTES is rejected by size" do
    assert_equal 64.megabytes, Twda::Source::MAX_BYTES
    stub_const(Twda::Source, :MAX_BYTES, 100) do
      assert_rejected Twda::Source.read(file_fixture("twda_sample.json")), :file_too_large, value: 100
    end
  end

  test "bytes that are not UTF-8 are rejected" do
    assert_rejected read_content("{\"a\": \"\xFF\xFE\"}".b), :invalid_encoding
  end

  test "invalid JSON is rejected" do
    assert_rejected read_content("{\"a\": "), :invalid_json
  end

  test "an array or an empty object at the top is rejected" do
    assert_rejected read_content("[]"), :not_a_deck_object
    assert_rejected read_content("{}"), :not_a_deck_object
    assert_rejected read_content("\"text\""), :not_a_deck_object
  end

  # --- TWDA-02: record-level rejections ------------------------------------

  test "a deck whose value is not an object is rejected" do
    assert_rejected read_mutated { |d| d["10008"] = [] }, :invalid_field, deck_id: "10008", field: "deck"
  end

  test "missing and divergent deck id are rejected" do
    assert_rejected read_mutated { |d| d["10008"].delete("id") }, :missing_field, deck_id: "10008", field: "id"
    assert_rejected read_mutated { |d| d["10008"]["id"] = "other" }, :id_mismatch, deck_id: "10008", value: "other"
    assert_rejected read_mutated { |d| d["10008"]["id"] = "" }, :invalid_field, deck_id: "10008", field: "id"
  end

  test "name that is not a string is rejected and a missing name too" do
    assert_rejected read_mutated { |d| d["10008"]["name"] = 5 }, :invalid_field, deck_id: "10008", field: "name", value: "5"
    assert_rejected read_mutated { |d| d["10008"].delete("name") }, :missing_field, deck_id: "10008", field: "name"
    assert_rejected read_mutated { |d| d["10008"]["name"] = nil }, :missing_field, deck_id: "10008", field: "name"
  end

  test "cards empty, absent or not an array are rejected" do
    assert_rejected read_mutated { |d| d["10008"]["cards"] = [] }, :invalid_field, deck_id: "10008", field: "cards"
    assert_rejected read_mutated { |d| d["10008"]["cards"] = {} }, :invalid_field, deck_id: "10008", field: "cards"
    assert_rejected read_mutated { |d| d["10008"].delete("cards") }, :missing_field, deck_id: "10008", field: "cards"
  end

  test "a line with count 0, 1000 or a string is rejected, 1 and 999 are accepted" do
    { 0 => false, 1000 => false, "2" => false, 1 => true, 999 => true }.each do |count, valid|
      result = read_mutated { |d| d["10008"]["cards"][1]["count"] = count }

      assert_equal valid, result.success?, "count #{count.inspect}"
      next if valid

      assert_rejected result, :invalid_field, deck_id: "10008", field: "cards[1].count", card_id: sample["10008"]["cards"][1]["id"]
    end
  end

  test "unknown kind, non-integer id and empty printed_name are rejected" do
    assert_rejected read_mutated { |d| d["10008"]["cards"][0]["kind"] = "Event" }, :invalid_field, field: "cards[0].kind"
    assert_rejected read_mutated { |d| d["10008"]["cards"][0].delete("kind") }, :missing_field, field: "cards[0].kind"
    assert_rejected read_mutated { |d| d["10008"]["cards"][0]["id"] = "100866" }, :invalid_field, field: "cards[0].id"
    assert_rejected read_mutated { |d| d["10008"]["cards"][0]["id"] = 1.5 }, :invalid_field, field: "cards[0].id"
    assert_rejected read_mutated { |d| d["10008"]["cards"][0]["printed_name"] = "" }, :invalid_field, field: "cards[0].printed_name"
  end

  test "a card repeated in the same deck is rejected" do
    result = read_mutated { |d| d["10008"]["cards"][1]["id"] = d["10008"]["cards"][0]["id"] }

    assert_rejected result, :duplicate_card, deck_id: "10008", card_id: sample["10008"]["cards"][0]["id"]
  end

  test "the same card in different decks is accepted" do
    ids = sample.values.flat_map { |deck| deck["cards"].map { _1["id"] } }
    assert_operator ids.size, :>, ids.uniq.size, "the sample should repeat a card across decks"
    assert Twda::Source.read(file_fixture("twda_sample.json")).success?
  end

  test "an event without date, with an invalid date or without name is rejected" do
    assert_rejected read_mutated { |d| d["10008"]["event"].delete("date") }, :missing_field, field: "event.date"
    assert_rejected read_mutated { |d| d["10008"]["event"]["date"] = "2025-02-30" }, :invalid_field, field: "event.date"
    assert_rejected read_mutated { |d| d["10008"]["event"]["date"] = "29/11/2025" }, :invalid_field, field: "event.date"
    assert_rejected read_mutated { |d| d["10008"]["event"]["name"] = "" }, :invalid_field, field: "event.name"
    assert_rejected read_mutated { |d| d["10008"].delete("event") }, :missing_field, field: "event"
    assert_rejected read_mutated { |d| d["10008"]["event"] = "x" }, :invalid_field, field: "event"
  end

  test "wrong optional types are invalid_field" do
    assert_rejected read_mutated { |d| d["10008"]["player"] = 3 }, :invalid_field, field: "player"
    assert_rejected read_mutated { |d| d["10008"]["raven"] = "1" }, :invalid_field, field: "raven"
    assert_rejected read_mutated { |d| d["10008"]["event"]["players_count"] = -1 }, :invalid_field, field: "event.players_count"
    assert_rejected read_mutated { |d| d["10008"]["event"]["online"] = "yes" }, :invalid_field, field: "event.online"
    assert_rejected read_mutated { |d| d["10008"]["event"]["country"] = { "name" => "X" } }, :missing_field, field: "event.country.code"
    assert_rejected read_mutated { |d| d["10008"]["cards"][0]["types"] = "Master" }, :invalid_field, field: "cards[0].types"
  end

  # --- D1 and TWDA-05 ------------------------------------------------------

  test "an empty deck name is valid and preserved (D1)" do
    result = read_mutated { |d| d["10008"]["name"] = "" }

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_equal "", result.dataset.decks.find { _1[:external_id] == "10008" }[:name]
  end

  test "null country, score and end_date and absent optional keys become nil without error (TWDA-05)" do
    result = read_mutated do |d|
      deck = d["10122"]
      deck.delete("author")
      deck.delete("raven")
      deck["player"] = nil
      deck["event"].delete("place")
      deck["event"]["end_date"] = nil
      deck["event"]["country"] = nil
      deck["cards"][0].delete("suffix")
      deck["cards"][0].delete("types")
    end

    assert result.success?, result.errors.map(&:to_h).inspect
    deck = result.dataset.decks.find { _1[:external_id] == "10122" }
    assert_equal [ nil, nil, nil, nil, nil, nil ],
                 deck.values_at(:author, :raven, :player, :score_round_gw, :score_round_vp, :score_win)
    event = result.dataset.events[deck[:event_key]]
    assert_equal [ nil, nil, nil ], event.values_at(:place, :end_date, :country_code)
    assert_equal [ nil, nil ], result.dataset.lines["10122"].first.values_at(:suffix, :card_types)
  end

  test "a score missing a subkey is invalid_field" do
    assert_rejected read_mutated { |d| d["10008"]["score"].delete("finals_vp") }, :invalid_field, deck_id: "10008", field: "score.finals_vp"
    assert_rejected read_mutated { |d| d["10008"]["score"] = 3 }, :invalid_field, field: "score"
  end

  # --- D2 --------------------------------------------------------------------

  def two_decks(first_event, second_event)
    { "a1" => deck_template("a1", first_event), "a2" => deck_template("a2", second_event) }
  end

  def deck_template(id, event)
    { "id" => id, "name" => "Deck #{id}", "event" => event, "player" => "P", "cards" => [
      { "id" => 100_001, "printed_name" => "Abactor", "count" => 1, "kind" => "Library", "types" => [ "Action" ] }
    ] }
  end

  test "two decks with the same url and different events yield 2 events (D2)" do
    url = "http://www.almadrava.net/damnans"
    result = read_content(two_decks(event_template("url" => url, "name" => "Spanish NC 2007 LCQ"),
                                    event_template("url" => url, "name" => "Continental MQ", "date" => "2007-06-01")))

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_equal 2, result.dataset.events.size
    assert_equal 2, result.dataset.decks.map { _1[:event_key] }.uniq.size
  end

  test "two decks without url and the same composite key yield 1 event (D2)" do
    result = read_content(two_decks(event_template("url" => ""), event_template("url" => nil)))

    assert result.success?
    assert_equal 1, result.dataset.events.size
    assert_empty result.warnings
  end

  test "divergent metadata under the same key warns and the first external_id wins (R9)" do
    result = read_content(two_decks(event_template("players_count" => 10), event_template("players_count" => 99, "rounds" => 5)))

    assert result.success?
    assert_equal 1, result.dataset.events.size
    assert_equal 10, result.dataset.events.values.first[:players_count]
    warning = result.warnings.sole
    assert_equal [ :event_conflict, "a2", "players_count, rounds" ], [ warning.key, warning.deck_id, warning.field ]
  end

  # --- limit of listed errors ------------------------------------------------

  test "60 invalid records yield 50 listed errors plus too_many_errors" do
    data = (1..60).to_h { |i| [ "d#{i}", deck_template("d#{i}", event_template).merge("name" => 1) ] }
    result = read_content(data)

    assert_not result.success?
    assert_equal 51, result.errors.size
    assert_equal 50, result.errors.count { _1.key == :invalid_field }
    assert_equal [ :too_many_errors, 10 ], result.errors.last.to_h.values_at(:key, :count)
  end

  test "all errors of one deck are accumulated in one pass" do
    result = read_mutated do |d|
      d["10008"]["name"] = 1
      d["10008"]["event"].delete("date")
      d["10008"]["cards"][0]["count"] = 0
    end

    assert_equal %i[invalid_field invalid_field missing_field], error_keys(result).sort
  end

  test "the source never touches the database" do
    queries = []
    callback = ->(*, payload) { queries << payload[:sql] unless payload[:name] == "SCHEMA" }
    ActiveSupport::Notifications.subscribed(callback, "sql.active_record") { Twda::Source.read(file_fixture("twda_sample.json")) }

    assert_empty queries
  end
end
