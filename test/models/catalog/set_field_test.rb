require "test_helper"

class Catalog::SetFieldTest < ActiveSupport::TestCase
  def token(abbrev, *segments)
    Catalog::SetField::Token.new(abbrev:, segments: segments.map { |code, quantity| Catalog::SetField::Segment.new(code:, quantity:) })
  end

  def parse(value) = Catalog::SetField.parse(value)

  test "rarity with quantity" do
    assert_equal [ token("Jyhad", [ "U", "2" ]) ], parse("Jyhad:U2")
  end

  test "precon code with quantity" do
    assert_equal [ token("CE", [ "PTo", "3" ]) ], parse("CE:PTo3")
  end

  test "several segments of one printing keep their order" do
    assert_equal [ token("KoT", [ "C", nil ], [ "B", "2" ]) ], parse("KoT:C/B2")
  end

  test "long precon code" do
    assert_equal [ token("SV5", [ "PPower", "1" ]) ], parse("SV5:PPower1")
    assert_equal [ token("Anthology", [ "LARP", "1" ]) ], parse("Anthology:LARP1")
  end

  test "print-on-demand token" do
    assert_equal [ token("POD", [ "DTC", nil ]) ], parse("POD:DTC")
  end

  test "token without a colon is a fixed set with one empty segment" do
    assert_equal [ token("Promo-20080203", [ "", nil ]) ], parse("Promo-20080203")
  end

  test "half quantity" do
    assert_equal [ token("EK", [ "C", "½" ]) ], parse("EK:C½")
  end

  test "numeric segment after Promo keeps the number as quantity" do
    assert_equal [ token("Promo", [ "", "202404235" ]) ], parse("Promo:202404235")
  end

  test "empty value has no printings" do
    assert_equal [], parse("")
    assert_equal [], parse(nil)
  end

  test "several tokens become several printings in order" do
    assert_equal [ token("FN", [ "U", "2" ]), token("POD", [ "DTC", nil ]) ], parse("FN:U2, POD:DTC")
  end

  test "a segment with an invalid character is Invalid" do
    assert_raises(Catalog::SetField::Invalid) { parse("Jyhad:U#2") }
    assert_raises(Catalog::SetField::Invalid) { parse("Jyhad:2U") }
    assert_raises(Catalog::SetField::Invalid) { parse("Bad Abbrev:C") }
  end

  test "a repeated set adds its segments to the same printing in order" do
    assert_equal [ token("KoT", [ "C", nil ], [ "U", "2" ]), token("EK", [ "R", nil ]) ], parse("KoT:C, EK:R, KoT:U2")
  end
end
