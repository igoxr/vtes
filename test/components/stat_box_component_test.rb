require "test_helper"

class Components::StatBoxComponentTest < ViewComponent::TestCase
  Badge = Components::StatBoxComponent::Badge

  def box(**, &) = render_inline(Components::StatBoxComponent.new(id: "box", title: "Cripta", icon: :person, **), &)

  test "LAY-92 draws the tile with the icon, the title and each badge in the header, and the content below it" do
    box(badges: [ Badge.new(label: "Cripta:", value: 84), Badge.new(label: "Capacidade média", value: "6,70", accent: true, seal: true) ]) { "<p>Conteúdo</p>".html_safe }

    assert_selector "section.stat-box[aria-labelledby=box-title] .stat-box-header .deck-tile svg[aria-hidden=true]"
    assert_selector "section.stat-box h3#box-title", text: "Cripta"
    assert_equal [ "Cripta: 84", "Capacidade média 6,70" ], page.all(".stat-badge").map { _1.text.squish }
    assert_selector ".stat-badge--accent .deck-line-capacity", text: "6,70"
    assert_selector ".stat-badge:not(.stat-badge--accent) strong", text: "84"
    assert_selector ".stat-box > :last-child", text: "Conteúdo"
  end

  test "LAY-92 a box without badge or aside has no badge group, and the aside is text, never a badge" do
    box { "x" }

    assert_selector ".stat-box-badges", count: 0

    box(aside: "Grupos 6–7")

    assert_selector ".stat-box-aside", text: "Grupos 6–7"
    assert_selector ".stat-badge", count: 0
  end

  test "LAY-94 no value of the header is written between brackets" do
    box(badges: [ Badge.new(label: "Cripta:", value: 12) ])

    assert_no_match(/\[\d+\]/, page.text)
  end
end
