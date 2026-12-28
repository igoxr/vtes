require "test_helper"

class DeckValidationsTest < ActionDispatch::IntegrationTest
  setup do
    reset_strategy_config!
    sign_in_as users(:one)
    @vampire = Card.create!(id: 200_960, kind: :crypt, name: "Record Vampire", card_type: "Vampire", crypt_group: "3")
    @master = Card.create!(id: 100_960, kind: :library, name: "Record Master", card_type: "Master")
    @deck = users(:one).decks.create!(name: "Registrado", public: true)
    @deck.replace_lines!(@vampire.id => 12, @master.id => 60)
  end

  def recorded = @deck.reload.values_at(:validated_ruleset_id, :validated_banlist_id, :validated_at)

  def publish_banlist = Banlist.current.tap { _1.update!(current: false) }.then { Banlist.create!(version: _1.version + 1, effective_on: Date.current, current: true) }

  def publish_ruleset
    format = formats(:standard)
    format.rulesets.update_all(current: false)
    format.rulesets.create!(format.rulesets.first.attributes.slice(*Format::RulesetLoader::LIMITS).merge(version: 2, current: true))
  end

  test "FMT-19 blocking errors and non-blocking warnings are listed in separate blocks" do
    @deck.deck_cards.find_by!(card: @master).update!(quantity: 59)
    publish_ruleset

    get deck_path(@deck)

    assert_select ".deck-legality-messages li", 1
    assert_select ".deck-legality-warnings", text: /#{I18n.t("decks.legality.outdated")}/
    assert_select ".deck-legality-warnings", text: /#{Regexp.escape(css_select(".deck-legality-messages li").text.strip)}/, count: 0
    assert_select ".deck-legality-messages", text: /#{I18n.t("decks.legality.outdated")}/, count: 0
  end

  test "FMT-20 the deck page shows format, ruleset version and banlist version" do
    publish_ruleset
    publish_banlist

    get deck_path(@deck)

    assert_select ".deck-validation-version", text: /V:EKN Standard Constructed · regras v2 · banlist v2/
  end

  test "FMT-06 renaming a deck without a format keeps the outdated warning" do
    publish_banlist
    record = recorded

    get edit_deck_path(@deck)
    selected = css_select("select[name='deck[format_id]'] option[selected]").first
    patch deck_path(@deck), params: { deck: { name: "Renomeado", format_id: selected["value"] } }

    assert_equal "Renomeado", @deck.reload.name
    assert_nil @deck.format_id
    assert_equal record, recorded
    follow_redirect!
    assert_select ".deck-legality-warnings", text: /#{I18n.t("decks.legality.outdated")}/
  end

  test "FMT-06 the form redrawn after a rejected save still keeps a deck without a format" do
    limited = create_limited_format

    patch deck_path(@deck), params: { deck: { name: "", format_id: limited.id } }

    assert_response :unprocessable_content
    assert_select "select[name='deck[format_id]'] option[value='']", text: "V:EKN Standard Constructed"
    assert_nil @deck.reload.format_id
  end

  test "FMT-17 a change of lines or of format records ruleset, banlist and time" do
    ruleset, banlist = formats(:standard).current_ruleset.id, banlists(:current_v1).id
    assert_equal [ ruleset, banlist ], recorded.first(2)

    travel_to Time.zone.parse("2027-01-10 12:00:00") do
      patch deck_card_path(@deck, @deck.deck_cards.find_by!(card: @master)), params: { deck_card: { quantity: 61 } }
      assert_equal Time.current, recorded.last
    end

    limited = create_limited_format
    travel_to Time.zone.parse("2027-02-10 12:00:00") do
      patch deck_path(@deck), params: { deck: { name: @deck.name, format_id: limited.id } }
      assert_equal [ limited.current_ruleset.id, banlist, Time.current ], recorded
    end
  end

  test "FMT-06 a newer ruleset or banlist shows the outdated warning to owner and visitor" do
    get deck_path(@deck)
    assert_select ".deck-legality-warnings", count: 0

    [ -> { publish_banlist }, -> { publish_ruleset } ].each do |publish|
      @deck.record_validation!
      publish.call

      get deck_path(@deck)
      assert_select ".deck-legality-warnings li", text: /Validação desatualizada/
      assert_select ".deck-legality-warnings button", text: "Revalidar"
    end

    sign_out
    get deck_path(@deck)
    assert_select ".deck-legality-warnings li", text: /Validação desatualizada/
    assert_select ".deck-legality-warnings button", count: 0
  end

  test "FMT-06 a deck never recorded shows no warning" do
    @deck.update_columns(validated_ruleset_id: nil, validated_banlist_id: nil, validated_at: nil)
    publish_banlist

    get deck_path(@deck)

    assert_select ".deck-legality-warnings", count: 0
  end

  test "FMT-18 Revalidar records the current versions and removes the warning" do
    banlist = publish_banlist

    travel_to Time.zone.parse("2027-03-01 09:00:00") do
      get deck_path(@deck)
      assert_select ".deck-legality-warnings form[action=?] button.btn-primary", deck_validation_path(@deck), "Revalidar"

      post deck_validation_path(@deck)

      assert_redirected_to deck_path(@deck)
      assert_equal [ formats(:standard).current_ruleset.id, banlist.id, Time.current ], recorded
      follow_redirect!
      assert_select ".deck-legality-warnings", count: 0
    end
  end

  test "FMT-21 another user's revalidation is not found and changes nothing" do
    publish_banlist
    before = recorded
    sign_in_as users(:two)

    post deck_validation_path(@deck)

    assert_response :not_found
    assert_equal before, recorded
  end
end
