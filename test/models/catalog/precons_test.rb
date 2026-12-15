require "test_helper"

class Catalog::PreconsTest < ActiveSupport::TestCase
  def build(*printings)
    Catalog::Precons.build(printings.map { |card_id, abbrev, segments| { card_id:, abbrev:, segments: } })
  end

  test "only segments outside the booster rarities and print-on-demand become products (LRF-08)" do
    result = build([ 1, "KoT", [ [ "C", nil ], [ "B", "2" ] ] ], [ 1, "POD", [ [ "DTC", nil ] ] ],
                   [ 1, "Promo", [ [ "", "202404235" ] ] ], [ 2, "CE", [ [ "U", "2" ], [ "R", nil ], [ "V", nil ] ] ])

    assert_equal [ { abbrev: "KoT", code: "B", slug: "kot-b", cards: { 1 => 2 } } ], result.products
    assert_empty result.errors
    assert_empty result.warnings
  end

  test "quantities are aggregated per card and a missing number is one copy, as VEKN states (LRF-09)" do
    result = build([ 1, "CE", [ [ "PB", nil ] ] ], [ 2, "CE", [ [ "PB", "4" ] ] ], [ 2, "V5A", [ [ "PB", "1" ] ] ])

    assert_equal({ [ "CE", "PB" ] => { 1 => 1, 2 => 4 }, [ "V5A", "PB" ] => { 2 => 1 } },
                 result.products.to_h { [ [ _1[:abbrev], _1[:code] ], _1[:cards] ] })
  end

  test "a product with a non-integer quantity has no identifiable list and is not published (LRF-09)" do
    result = build([ 1, "EK", [ [ "PX", "½" ] ] ], [ 2, "EK", [ [ "PX", "1" ] ] ], [ 2, "EK", [ [ "C", "½" ] ] ])

    assert_empty result.products
    assert_equal [ Catalog::ImportError.new(key: :unpublished_precon, value: "EK:PX") ], result.warnings
  end

  test "two products that would share a slug are an error" do
    result = build([ 1, "NB2", [ [ "PBH", "1" ], [ "PBh", "1" ] ] ])

    assert_equal [ Catalog::ImportError.new(key: :duplicate_precon_slug, value: "nb2-pbh") ], result.errors
  end
end
