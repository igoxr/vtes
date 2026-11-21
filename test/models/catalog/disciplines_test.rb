require "test_helper"

class Catalog::DisciplinesTest < ActiveSupport::TestCase
  # The 36 crypt codes of the real ZIP (design table).
  CRYPT_CODES = %w[abo ani aus cel chi dai def dem dom for inn jud mar mel myt nec obe obf obl obt
                   pot pre pro qui red san ser spi tem tha thn val ven vic vis viz].freeze

  # The 39 library names of the real ZIP (design table).
  LIBRARY_NAMES = %w[Abombwe Animalism Auspex Celerity Chimerstry Daimoinon Defense Dementation Dominate
                     Flight Fortitude Innocence Judgment Maleficia Martyrdom Melpominee Mytherceria
                     Necromancy Obeah Obfuscate Oblivion Obtenebration Potence Presence Protean Quietus
                     Redemption Sanguinus Serpentis Spiritus Striga Temporis Thanatosis Thaumaturgy
                     Valeren Vengeance Vicissitude Visceratika Vision].freeze

  test "every crypt code of the source maps, at both levels" do
    assert_equal 36, CRYPT_CODES.size
    CRYPT_CODES.each do |code|
      assert_equal [ [ code, :inferior ] ], Catalog::Disciplines.parse_crypt(code)
      assert_equal [ [ code, :superior ] ], Catalog::Disciplines.parse_crypt(code.upcase)
    end
  end

  test "every library name of the source maps, including fli, mal and str" do
    assert_equal 39, LIBRARY_NAMES.size
    LIBRARY_NAMES.each do |name|
      abbrev = Catalog::Disciplines.parse_library(name).sole.last
      assert_equal name, Catalog::Disciplines::MAP.fetch(abbrev)
    end
    assert_equal [ [ 1, "fli" ] ], Catalog::Disciplines.parse_library("Flight")
    assert_equal [ [ 1, "mal" ] ], Catalog::Disciplines.parse_library("Maleficia")
    assert_equal [ [ 1, "str" ] ], Catalog::Disciplines.parse_library("Striga")
  end

  test "crypt case gives the level" do
    assert_equal [ [ "ani", :inferior ], [ "aus", :superior ] ], Catalog::Disciplines.parse_crypt("ani AUS")
  end

  test "crypt -none- means no discipline" do
    assert_equal [], Catalog::Disciplines.parse_crypt("-none-")
  end

  test "library & keeps one group" do
    assert_equal [ [ 1, "pot" ], [ 1, "pre" ] ], Catalog::Disciplines.parse_library("Potence & Presence")
  end

  test "library / opens a new group" do
    assert_equal [ [ 1, "spi" ], [ 2, "ani" ] ], Catalog::Disciplines.parse_library("Spiritus/Animalism")
  end

  test "empty library discipline means no requirement" do
    assert_equal [], Catalog::Disciplines.parse_library("")
    assert_equal [], Catalog::Disciplines.parse_library(nil)
  end

  test "unknown tokens raise Unknown" do
    assert_raises(Catalog::Disciplines::Unknown) { Catalog::Disciplines.parse_crypt("xyz") }
    assert_raises(Catalog::Disciplines::Unknown) { Catalog::Disciplines.parse_crypt("Ani") }
    assert_raises(Catalog::Disciplines::Unknown) { Catalog::Disciplines.parse_library("xyz") }
  end
end
