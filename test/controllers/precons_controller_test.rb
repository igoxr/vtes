require "test_helper"

class PreconsControllerTest < ActionDispatch::IntegrationTest
  setup { assert import_catalog_fixture.success? }

  def rows(selector) = css_select(selector).map { |row| row.css("td").map { _1.text.squish } }

  test "the listing shows every loaded bundle/precon by label and links to its detail (LRF-08)" do
    get precons_path

    assert_response :success
    assert_select "h1", "Bundles e precons"
    labels = css_select("tbody tr td:first-child a").to_h { [ _1.text.squish, _1["href"] ] }
    assert_equal Precon.count, labels.size
    assert_equal 15, labels.size
    assert_equal "/precons/httb-psal", labels.fetch("Heirs to the Blood · PSal")
    assert_equal "/precons/kot-b", labels.fetch("Keepers of Tradition · B")
    assert_not labels.keys.any? { _1.include?("DTC") || _1.end_with?(" · C") }, "rarity and print-on-demand codes are not products"
    assert_includes rows("tbody tr"), [ "Heirs to the Blood · PSal", "Heirs to the Blood", "03/02/2010", "1", "2" ]
  end

  test "the listing and the main nav link to the precons page (LRF-08)" do
    get root_path

    assert_select "body > nav a[href='#{precons_path}']", "Precons"
    assert_select "#sidebar a[href='#{precons_path}']", "Precons"
  end

  test "a product shows its crypt and library cards with the source quantities (LRF-09)" do
    get precon_path("httb-psal")

    assert_response :success
    assert_select "h1", "Heirs to the Blood · PSal"
    assert_select "h2#precon-crypt", "Cripta (1 carta)"
    assert_select "h2#precon-library", "Biblioteca (2 cartas)"
    crypt, library = css_select("table").map { |table| table.css("tbody tr").map { |row| row.css("td").map { _1.text.squish } } }
    assert_equal [ [ "1", "Nameless Wanderer", "Vampire" ] ], crypt
    assert_equal [ [ "2", "Abbot", "Action Modifier/Reaction" ] ], library
    assert_select "a[href='#{card_path(Card.find(100002))}']", "Abbot"
  end

  test "a product with only one kind of card omits the other section (LRF-09)" do
    get precon_path("kot-b")

    assert_select "h2#precon-crypt", "Cripta (2 cartas)"
    assert_select "h2#precon-library", count: 0
  end

  test "an unknown product answers not found" do
    get precon_path("v5-dtc")

    assert_response :not_found
    assert_select "h1", "Produto não encontrado"
  end
end
