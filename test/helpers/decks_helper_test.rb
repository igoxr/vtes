require "test_helper"

class DecksHelperTest < ActionView::TestCase
  def origin(cards: 2, copies: 3, twda_deck_id: 7)
    Deck::TwdaOrigin.new(twda_deck_id:, twda_external_id: "10009", twda_name: "4 Tupdog",
                         unrecognized_cards: cards, unrecognized_copies: copies)
  end

  def badge(...) = Nokogiri::HTML5.fragment(twda_origin_badge(origin(...))).elements.sole

  {
    [ 1, 1 ] => "1 cópia de 1 carta não reconhecida no catálogo",
    [ 3, 1 ] => "3 cópias de 1 carta não reconhecida no catálogo",
    [ 3, 2 ] => "3 cópias de 2 cartas não reconhecidas no catálogo"
  }.each do |(copies, cards), text|
    test "the icon is named and described as #{text} (USA-16, USA-18)" do
      element = badge(copies:, cards:)

      assert_equal [ "⚠", text, text, "0" ],
                   [ element.text, element["title"], element["aria-label"], element["tabindex"] ]
    end
  end

  test "there is no badge without an origin or without unrecognized cards (USA-17)" do
    assert_nil twda_origin_badge(nil)
    assert_nil twda_origin_badge(origin(cards: 0, copies: 0))
  end

  test "the icon links to the source TWDA deck while it exists (USA-56)" do
    element = badge

    assert_equal [ "a", "/twda/10009" ], [ element.name, element["href"] ]
    assert_nil element["role"]
  end

  test "without the source deck the icon is a focusable named image with no link (USA-56)" do
    element = badge(twda_deck_id: nil)
    text = "3 cópias de 2 cartas não reconhecidas no catálogo"

    assert_equal [ "span", "img", nil, "0", text, text, "⚠" ],
                 [ element.name, element["role"], element["href"], element["tabindex"], element["title"],
                   element["aria-label"], element.text ]
  end

  test "LAY-107 the header summary puts each clan in a strong, escaped, and leaves the other parts as text" do
    side = Struct.new(:clans, :total)
    statistics = Struct.new(:crypt, :library).new(side.new({ "Brujah" => 3, "<i>Fake</i> & Co" => 1 }, 4), side.new({}, 0))
    legality = Struct.new(:crypt_groups).new([ 3, 4 ])

    summary = deck_header_summary(statistics, legality)

    assert_predicate summary, :html_safe?
    assert_equal "Clã <strong>Brujah</strong>, <strong>&lt;i&gt;Fake&lt;/i&gt; &amp; Co</strong> · Grupos 3–4 · Cripta 4", summary
    assert_nil deck_header_summary(Struct.new(:crypt, :library).new(side.new({}, 0), side.new({}, 0)), Struct.new(:crypt_groups).new([]))
  end
end
