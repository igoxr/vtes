require "test_helper"

class Catalog::AttributeClassifierTest < ActiveSupport::TestCase
  def crypt(text:, type: "Vampire", title: nil, advanced: false, banned: nil)
    Catalog::AttributeClassifier.crypt(type:, text:, title:, advanced:, banned:)
  end

  def library(requirement:, burn_option: false, banned: nil)
    Catalog::AttributeClassifier.library(requirement:, burn_option:, banned:)
  end

  def sects(attributes) = attributes.select { |category, _| category == "sect" }.map(&:last)

  # CAT-29, CAT-31
  test "Type Imbued gives sect imbued and ignores the header" do
    assert_equal [ [ "sect", "imbued" ] ], crypt(type: "Imbued", text: "Sabbat: +1 bleed.")
  end

  test "Laibon header gives laibon, in any case" do
    assert_equal [ "laibon" ], sects(crypt(text: "Laibon: +1 strength."))
    assert_equal [ "laibon" ], sects(crypt(text: "laibon magaji: +1 strength."))
  end

  test "library Requirement imbued is the sect imbued and non-camarilla is only a trait" do
    assert_equal [ [ "sect", "imbued" ] ], library(requirement: "imbued")
    assert_equal [ [ "trait", "non-camarilla" ] ], library(requirement: "non-camarilla")
  end

  test "crypt sect from the first word of the header" do
    assert_equal [ "sabbat" ], sects(crypt(text: "Sabbat cardinal: Aaradhya can unlock."))
    assert_equal [ "camarilla" ], sects(crypt(text: "Advanced, Camarilla: +1 bleed."))
    assert_equal [ "independent" ], sects(crypt(text: "Independent. 2 votes (titled): +1 bleed."))
  end

  # Real lines of vtescrypt.csv: braces around the sect word are markup and do
  # not change the sect; the card text itself stays literal (Q4).
  test "crypt header {Anarch} gives anarch (200655 Jack Drake)" do
    text = "{Anarch}: When you put a younger vampire in play from your uncontrolled region, " \
           "that vampire may burn a blood to become anarch. +1 strength."

    assert_equal [ "anarch" ], sects(crypt(text:))
  end

  test "crypt header Independent{} gives independent and later braces do not leak (200293 Count Germaine)" do
    text = "Independent{}: Germaine gets +2 bleed {against} a Methuselah who controls a titled " \
           "non-Independent{, non-Anarch} vampire."

    assert_equal [ "independent" ], sects(crypt(text:))
  end

  test "crypt header without a known sect gives no sect (Not Required)" do
    assert_equal [], crypt(text: "During your untap phase, burn 1 blood.")
  end

  test "crypt text never creates traits (CAT-26)" do
    assert_equal [ [ "sect", "sabbat" ] ], crypt(text: "Sabbat. Black Hand: +1 strength. Red List.")
  end

  test "crypt title column and structured traits" do
    attributes = crypt(text: "Camarilla prince: +1 bleed.", title: "prince", advanced: true, banned: "2020")

    assert_equal [ [ "sect", "camarilla" ], [ "title", "prince" ], [ "trait", "advanced" ], [ "trait", "banned" ] ], attributes
  end

  test "library titles from the Requirement list" do
    assert_equal [ [ "title", "justicar" ], [ "title", "inner circle" ] ], library(requirement: "justicar,inner circle")
  end

  test "library negation is a trait and titled is a title" do
    assert_equal [ [ "trait", "non-anarch" ], [ "title", "titled" ] ], library(requirement: "non-anarch,titled")
  end

  test "library sect items, ignoring case" do
    assert_equal [ [ "sect", "anarch" ] ], library(requirement: "anarch")
    assert_equal [ [ "sect", "independent" ] ], library(requirement: "Independent")
  end

  test "library structured traits: burn option and banned" do
    assert_equal [ [ "trait", "black hand" ], [ "trait", "burn_option" ], [ "trait", "banned" ] ],
                 library(requirement: "black hand", burn_option: true, banned: "1995")
  end

  test "library without requirement has no attributes" do
    assert_equal [], library(requirement: nil)
  end
end
