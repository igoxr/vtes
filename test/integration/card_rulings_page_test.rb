require "test_helper"

class CardRulingsPageTest < ActionDispatch::IntegrationTest
  setup do
    assert import_catalog_fixture.success?
    assert Sources::KrcgCardsImporter.new(Rails.root.join("test/fixtures/files/krcg/vtes.json")).call.success?
  end

  test "SRC-19 the card page lists each current ruling with its source and reliability level" do
    get card_path(Card.find(200001))

    assert_select "h2#card-rulings", "Arbitragens"
    assert_select ".card-rulings li", 2
    assert_select ".card-rulings li", /Usable in torpor, like Abbot\./
    assert_select ".card-rulings li small", text: /Fonte: KRCG, rulings e traduções \(nível L2\)/, count: 2
  end

  test "SRC-19 only http and https references are links" do
    get card_path(Card.find(200001))

    assert_equal [ "https://usenet.krcg.org/t/KMg4MwD-Jn0/#m1", "http://example.org/ank" ],
                 css_select(".card-rulings a").map { _1["href"] }
    assert_select ".card-rulings", /ANK 20200101/
    assert_not_includes response.body, "javascript:"
  end

  test "SRC-19 retired rulings and translations are not shown, and a card without rulings omits the section" do
    CardRuling.where(card_id: 200001).update_all(current: false)

    get card_path(Card.find(200001))

    assert_response :success
    assert_select "h2#card-rulings", 0
    assert_not_includes response.body, "Pariente de Aabbt"
    assert_not_includes response.body, "Texte français."
  end

  test "SRC-14 the card page only links to the card on vdb.im" do
    get card_path(Card.find(200002))

    assert_select "a[href=?]", "https://vdb.im/cards/200002", text: /Ver no VDB/
  end
end
