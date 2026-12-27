require "test_helper"

module Sources
  class KrcgCardsImporterTest < ActiveSupport::TestCase
    FIXTURE = Rails.root.join("test/fixtures/files/krcg/vtes.json")

    setup { assert import_catalog_fixture.success? }

    def fixture_data = JSON.parse(FIXTURE.read)

    def import(data = fixture_data)
      file = Tempfile.new([ "vtes", ".json" ])
      file.write(data.is_a?(String) ? data : JSON.generate(data))
      file.flush
      (@files ||= []) << file
      KrcgCardsImporter.new(file.path).call
    end

    def snapshot
      [ CardRuling, CardRulingReference, CardTranslation ].map { |model| model.order(:id).map(&:attributes) }
    end

    test "SRC-07 attaches rulings and translations to the cards by VEKN ID at level L2" do
      result = import

      assert result.success?, result.messages.inspect
      assert_equal({ cards: 2, rulings: 3, translations: 2 }, result.counts)
      assert_equal [ :unknown_card ], result.warnings.map(&:key)
      assert_includes result.messages.join(" "), "999999"

      source = Source.find_by!(slug: "krcg_vtes")
      assert_equal "L2", source.reliability_level
      torpor, twice = Card.find(200001).current_rulings.to_a
      assert_equal [ "Torpor", nil ], [ torpor.group_name, twice.group_name ]
      assert_equal source, torpor.source
      assert_equal [ "en", 1, "200001:#{torpor.content_hash}" ], [ torpor.language, torpor.version, torpor.external_id ]
      assert_not_nil torpor.collected_at
      assert_equal [ "ANK 20200101", "ANK 20200202" ], twice.references.map(&:label)

      translations = Card.find(200001).card_translations.order(:language)
      assert_equal [ [ "es", "Pariente de Aabbt", "Ambiente." ], [ "fr", "Parent d'Aabbt", nil ] ],
                   translations.map { [ _1.language, _1.name, _1.flavor_text ] }
      assert translations.all? { _1.current && _1.version == 1 && _1.source == source }
    end

    test "SRC-07 reimporting the same file writes nothing new" do
      assert import.success?
      before = snapshot

      assert import.success?
      assert_equal before, snapshot
    end

    test "SRC-07 an invalid file is rejected whole and changes nothing" do
      assert import.success?
      before = snapshot
      broken = fixture_data
      broken[1]["rulings"][0]["text"] = 7
      nul = fixture_data
      nul[0]["i18n"]["fr"]["name"] = "a\u0000b"
      no_rulings = fixture_data.each { _1.delete("rulings") }

      [ "{", "[]", "{}", broken, nul, no_rulings, fixture_data + [ fixture_data.first ] ].each do |data|
        result = import(data)
        assert_not result.success?, data.inspect.truncate(100)
        assert_not_empty result.messages
      end
      assert_equal before, snapshot
    end

    test "SRC-03 a changed ruling and translation keep the previous version and mark the new one current" do
      assert import.success?
      old_ruling = Card.find(200001).current_rulings.first
      data = fixture_data
      data[0]["rulings"][0]["text"] = "New wording."
      data[0]["i18n"]["fr"]["text"] = "Nouveau texte."

      assert import(data).success?

      assert_equal false, old_ruling.reload.current
      assert_equal "Usable in torpor, like {100002|Abbot}. [LSJ 20011022]", old_ruling.text
      assert_equal 1, old_ruling.references.size
      assert_equal [ "Cannot be played twice. [ANK 20200101]", "New wording." ], Card.find(200001).current_rulings.map(&:text)
      french = CardTranslation.where(card_id: 200001, language: "fr").order(:version)
      assert_equal [ [ 1, false, "Texte français." ], [ 2, true, "Nouveau texte." ] ],
                   french.map { [ _1.version, _1.current, _1.text ] }
      assert_equal 1, CardTranslation.where(card_id: 200001, language: "es").count
    end

    test "SRC-16 an absent ruling or translation is retired and kept, and returns as a new row" do
      assert import.success?
      data = fixture_data
      data[0]["rulings"] = []
      data[0]["i18n"].delete("fr")
      data.delete_at(1)

      assert import(data).success?

      assert_equal 3, CardRuling.count
      assert_equal 0, CardRuling.where(current: true).count
      assert_equal [ [ "es", true ], [ "fr", false ] ], CardTranslation.order(:language).pluck(:language, :current)

      assert import.success?

      assert_equal [ 6, 3 ], [ CardRuling.count, CardRuling.where(current: true).count ]
      assert_equal [ [ 1, false ], [ 2, true ] ],
                   CardTranslation.where(language: "fr").order(:version).pluck(:version, :current)
    end

    test "SRC-16 a retired catalog card still receives its rulings" do
      Card.where(id: 200001).update_all(retired_at: Time.current)

      assert import.success?
      assert_equal 2, Card.find(200001).current_rulings.size
    end

    test "SRC-17 a vtes.json lacking more than 1% of the active cards is rejected with both counts" do
      data = hundred_cards
      assert import(data).success?
      before = snapshot

      result = with_max_card_drop(0.01) { import(data.drop(2)) }

      assert_not result.success?
      assert_equal [ :too_many_cards_missing ], result.errors.map(&:key)
      assert_includes result.messages.join(" "), "2/100"
      assert_equal before, snapshot
    end

    test "SRC-17 a vtes.json lacking exactly 1% of the active cards passes" do
      data = hundred_cards

      assert with_max_card_drop(0.01) { import(data.drop(1)) }.success?
    end

    private

    # Tops the catalog up to 100 active cards and returns a file listing all of them.
    def hundred_cards
      now = Time.current
      Card.insert_all!((1..88).map do |n|
        { id: 300_000 + n, name: "Filler #{n}", card_type: "Action", kind: "library", text: "x", created_at: now, updated_at: now }
      end)
      Card.active.ids.map do |id|
        { "id" => id, "rulings" => [ { "group" => "", "text" => "Ruling #{id}", "references" => [] } ], "i18n" => {} }
      end
    end

    def with_max_card_drop(value)
      previous = Rails.configuration.x.sources.max_card_drop
      Rails.configuration.x.sources.max_card_drop = value
      yield
    ensure
      Rails.configuration.x.sources.max_card_drop = previous
    end
  end
end
