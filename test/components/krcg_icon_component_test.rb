require "test_helper"

class KrcgIconComponentTest < ViewComponent::TestCase
  Krcg = Components::KrcgIconComponent

  ABBREVS = %w[abo ani aus cel chi dai def dem dom fli for inn jud mal mar mel myt nec obe obf obl obt pot pre pro qui
               red san ser spi str tem tha thn val ven vic vis viz].freeze

  test "LAY-38 a discipline icon is an inline svg, decorative without a label and named with one" do
    render_inline(Krcg.discipline("pot"))
    assert_selector "svg.icon.icon-krcg.icon-krcg--discipline[data-krcg='disc/inf/pot'][aria-hidden=true][focusable=false] path[fill=currentColor]"
    assert_no_selector "svg[role], svg[aria-label]"

    render_inline(Krcg.discipline("pot", level: :superior, label: "Potence superior"))
    assert_selector "svg[data-krcg='disc/sup/pot'][role=img][aria-label='Potence superior']"
    assert_no_selector "svg[aria-hidden]"
  end

  test "LAY-38 a card type icon is an inline svg, decorative without a label and named with one" do
    render_inline(Krcg.card_type("Political Action"))
    assert_selector "svg.icon-krcg.icon-krcg--type[data-krcg='icon/political'][aria-hidden=true][focusable=false]"

    render_inline(Krcg.card_type("Action Modifier", label: "Action Modifier"))
    assert_selector "svg[data-krcg='icon/modifier'][role=img][aria-label='Action Modifier']"
  end

  test "LAY-38 every catalog discipline and card type with an icon resolves to its KRCG file" do
    renamed = { "fli" => "flight", "jud" => "jus", "viz" => "vin" }
    ABBREVS.each do |abbrev|
      render_inline(Krcg.discipline(abbrev))
      assert_selector "svg[data-krcg='disc/inf/#{renamed.fetch(abbrev, abbrev)}']"
    end

    { "Master" => "master", "Action" => "action", "Action Modifier" => "modifier", "Political Action" => "political",
      "Ally" => "ally", "Combat" => "combat", "Equipment" => "equipment", "Reaction" => "reaction", "Reflex" => "reflex",
      "Retainer" => "retainer", "Power" => "power", "Conviction" => "conviction", "Event" => "event" }.each do |type, file|
      render_inline(Krcg.card_type(type))
      assert_selector "svg[data-krcg='icon/#{file}']"
    end
  end

  test "LAY-38 a superior level, a type or a discipline without a file has no icon" do
    %w[def inn jud mar red ven viz fli].each { assert_nil Krcg.discipline(_1, level: :superior), _1 }
    [ "Vampire", "Imbued", "Unknown", "", nil ].each { assert_nil Krcg.card_type(_1), _1.inspect }
    [ "xyz", "../icon/combat", nil ].each { assert_nil Krcg.discipline(_1), _1.inspect }
    assert_raises(ArgumentError) { Krcg.discipline("pot", level: :base) }
  end

  test "LAY-38 no copied or action svg uses the word none or carries active content" do
    files = Rails.root.glob("app/assets/{krcg,icons}/**/*.svg")

    assert_operator files.size, :>, 83
    assert_empty files.select { _1.read.match?(/\bnone\b|<script|<foreignObject|href=|\son[a-z]+=|<\?xml|<!DOCTYPE/i) }
  end
end
