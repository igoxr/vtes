require "test_helper"

class CardsControllerTest < ActionDispatch::IntegrationTest
  CRYPT_NAMES = [ "Aabbt Kindred", "Aaradhya, The Callous Tyrant", "Céleste Ancien", "Mzee", "Nameless Wanderer", "Sister Vigil" ].freeze
  LIBRARY_NAMES = [ ".44 Magnum", "Abbot", "Independent Gambit", "Path Devotion", "Spirit Ward", "Unaligned Vote" ].freeze

  setup { assert import_catalog_fixture.success? }

  def listed_names
    css_select("ul li a").map { _1.text.strip }
  end

  test "the catalog is public and needs no session (CAT-15)" do
    get cards_path

    assert_response :success
  end

  test "the default tab is crypt and lists only crypt cards (CAT-08)" do
    get cards_path

    assert_equal CRYPT_NAMES.sort_by { I18n.transliterate(_1).downcase }, listed_names
  end

  test "kind=library lists only library cards (CAT-08)" do
    get cards_path(kind: "library")

    assert_equal LIBRARY_NAMES, listed_names
  end

  test "an unknown kind falls back to crypt" do
    get cards_path(kind: "deck")

    assert_equal CRYPT_NAMES.size, listed_names.size
    assert_includes listed_names, "Mzee"
  end

  test "title and tab texts come from pt-BR.yml (CAT-19)" do
    get cards_path

    assert_select "title", text: "Catálogo de cartas"
    assert_select "h1", text: "Catálogo de cartas"
    assert_select "nav strong", text: "Cripta"
    assert_select "nav a[href=?]", cards_path(kind: "library"), text: "Biblioteca"
    assert_select ".translation_missing", count: 0
  end

  test "a NUL byte in the term does not break the public page" do
    get cards_path, params: { q: "mzee\0" }

    assert_response :success
    assert_equal [ "Mzee" ], listed_names
  end
end
