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
end
