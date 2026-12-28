require "test_helper"

class BannedCardScreensTest < ActionDispatch::IntegrationTest
  setup do
    assert import_catalog_fixture.success?
    @listed = Card.find(200_006)
    @other = Card.find(200_001)
    Banlist::Entry.delete_all
    ban!(@other, 2027)
  end

  def names(**params) = Catalog::CardSearch.new(kind: "crypt", **params).results.records.map(&:name)

  test "FMT-25 the card page shows the ban of the current banlist" do
    get card_path(@other)
    assert_select ".card-attribute", text: /Banida\s+2027/
    assert_select ".card-attribute", text: /Características.*banned/m

    get card_path(@listed)
    assert_select ".card-attribute", text: /Banida\s+#{I18n.t("cards.show.not_informed")}/
    assert_select ".card-attribute", text: /Características.*banned/m, count: 0
  end

  test "FMT-25 the banned trait filter combined with a value holding a question mark answers the request" do
    get cards_path, params: { kind: "crypt", traits: [ "banned", "what?" ] }

    assert_response :success
    assert_match ERB::Util.html_escape(@other.name), response.body
    assert_no_match ERB::Util.html_escape(@listed.name), response.body
  end

  test "FMT-25 the banned trait filter and its option follow the current banlist" do
    assert_equal [ @other.name ], names(traits: [ "banned" ])
    assert_includes Catalog::FilterOptions.for("crypt").traits, "banned"

    Banlist::Entry.delete_all

    assert_empty names(traits: [ "banned" ])
    assert_not_includes Catalog::FilterOptions.for("crypt").traits, "banned"
  end
end
