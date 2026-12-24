require "test_helper"

class CardsHelperTest < ActionView::TestCase
  include CardsHelper

  test "filter_checkboxes renders one checked-by-selection btn-check checkbox per option (BSD-08)" do
    html = Nokogiri::HTML.fragment(filter_checkboxes("clans", [ "Brujah", "Gangrel" ], [ "Gangrel" ]))

    assert_equal 2, html.css("input.btn-check[type=checkbox][name='clans[]']").size
    assert_equal [ "Gangrel" ], html.css("input[checked]").map { _1[:value] }
    html.css("input").each { |input| assert_equal input[:id], input.next_element[:for] }
    assert_equal %w[clans-0 clans-1], html.css("input").map { _1[:id] }
  end

  test "filter_checkboxes uses default when nothing was submitted and marks icons decorative (BSD-08)" do
    html = Nokogiri::HTML.fragment(filter_checkboxes("sects", [ [ "Qualquer", "any" ], [ "Camarilla", "camarilla" ] ], [], default: "any"))
    assert_equal [ "any" ], html.css("input[checked]").map { _1[:value] }

    html = Nokogiri::HTML.fragment(filter_checkboxes("clans", [ "Brujah" ], [], icons: { "Brujah" => "b" }, icon_kind: :clan))
    assert_equal 1, html.css("label.btn span.icon.icon--clan[aria-hidden=true]").size
  end

  test "filter_radios renders radios with the plain name and checks the match (BSD-08)" do
    html = Nokogiri::HTML.fragment(filter_radios("set_mode", [ [ "Qualquer", "any" ], [ "Todos", "all" ] ], "all"))

    assert_equal 2, html.css("input.btn-check[type=radio][name=set_mode]").size
    assert_equal [ "all" ], html.css("input[checked]").map { _1[:value] }
  end

  test "filter_radios checks the first option when nothing matches and keeps an empty value (BSD-08)" do
    html = Nokogiri::HTML.fragment(filter_radios("print_status", [ [ "Qualquer", "" ], [ "Impresso", "printed" ] ], "bogus"))

    assert_equal [ "" ], html.css("input[checked]").map { _1[:value] }
    assert_equal 1, html.css("input[type=radio][value='']").size
  end

  test "LAY-38 the helpers draw svgs for disciplines and card types and leave the rest as text" do
    Discipline.create!(abbrev: "for", name: "Fortitude")
    html = ->(markup) { Nokogiri::HTML.fragment(markup) }

    assert_equal "disc/inf/for", html.(discipline_name_icon("Fortitude")).at_css("svg[aria-hidden=true]")["data-krcg"]
    assert_nil discipline_name_icon("Unknown")
    assert_nil discipline_icon("xyz")
    assert_nil card_type_icon("Vampire")
    named = html.(discipline_icon("for", level: :superior, label: "Fortitude superior")).at_css("svg")
    assert_equal [ "disc/sup/for", "img", "Fortitude superior" ], %w[data-krcg role aria-label].map { named[_1] }

    double = html.(card_type_with_icons("Action/Reaction"))
    assert_equal "Action/Reaction", double.text
    assert_equal %w[icon/action icon/reaction], double.css("svg").map { _1["data-krcg"] }

    types = html.(filter_checkboxes("types", [ "Ally", "Imbued" ], [], icon_kind: :type))
    assert_equal [ "Ally", "Imbued" ], types.css("label").map { _1.text.strip }
    assert_equal [ "icon/ally" ], types.css("label svg[aria-hidden=true]").map { _1["data-krcg"] }
  end

  test "dimension_icon gives a clan its font glyph, decorative, and a clan without one nothing (LAY-83)" do
    html = Nokogiri::HTML.fragment(dimension_icon("clan", "Ventrue"))

    assert_equal 1, html.css("span.icon.icon--clan[aria-hidden=true]").size
    assert_equal CardsHelper::CLAN_ICONS["Ventrue"], html.text
    assert_nil dimension_icon("clan", "Clan Without Glyph")
    assert_nil dimension_icon("group", "3")
  end
end
