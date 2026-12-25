require "test_helper"

class Components::DistributionComponentTest < ViewComponent::TestCase
  Row = Components::DistributionComponent::Row

  def rows(*pairs) = pairs.map { |label, copies, share, tone| Row.new(label:, copies:, share:, tone: tone || "deck-tone--1") }

  def distribution(rows, **) = render_inline Components::DistributionComponent.new(title: "Cartas por clã", rows:, bar_label: "Proporção dos clãs", **)

  test "LAY-117 each legend item is a plain list item with no control, so the chip is only a look" do
    distribution(rows([ "Ventrue", 2, 66.7 ], [ "Brujah", 1, 33.3, "deck-tone--2" ]))

    assert_selector "ul.deck-distribution-legend > li.deck-distribution-item", count: 2
    %w[a button input select [tabindex] [role=button]].each { assert_no_selector "ul.deck-distribution-legend #{_1}" }
    assert_selector "li.deck-distribution-item > .deck-detail-share", count: 2
  end

  test "LAY-83 draws the title, the bar with one segment per row summing 100 and a legend line with name, copies and percentage" do
    distribution(rows([ "Ventrue", 2, 66.7 ], [ "Brujah", 1, 33.3, "deck-tone--2" ]))

    assert_selector ".deck-distribution h3", text: "Cartas por clã"
    assert_selector "svg.deck-detail-bar[role=img][aria-label='Proporção dos clãs'] rect", count: 2
    widths = page.all("svg rect", visible: :all).map { _1["width"].to_f }
    assert_in_delta 100, widths.sum, 0.05
    assert_equal [ "Ventrue 2 cópias 66,7%", "Brujah 1 cópia 33,3%" ], page.all("ul.deck-distribution-legend li").map { _1.text.squish }
    assert_selector "svg rect.deck-tone--2"
  end

  test "LAY-83 the percentage is of the section, so the rows may sum past 100" do
    distribution(rows([ "Action", 5, 100.0 ], [ "Combat", 3, 60.0 ]))

    assert_equal [ "Action 5 cópias 100%", "Combat 3 cópias 60%" ], page.all("li").map { _1.text.squish }
  end

  test "LAY-83 shows the icon of a row before its name and none when it has none" do
    render_inline Components::DistributionComponent.new(title: "T", bar_label: "B", rows: [
      Row.new(label: "Animalism", copies: 3, share: 50.0, icon: '<svg class="krcg-icon" aria-hidden="true"></svg>'.html_safe, tone: "deck-tone--1"),
      Row.new(label: "Sem disciplina", copies: 3, share: 50.0, tone: "deck-tone--none")
    ])

    assert_selector "li:first-child svg.krcg-icon[aria-hidden=true]"
    assert_selector "li:last-child svg", count: 0
    assert_selector "li", count: 2
  end

  test "LAY-83 a tenth row starts the colours again and every value is text" do
    items = (1..10).map { |index| [ "Clã #{index}", 1, 10.0, "deck-tone--#{(index - 1) % 9 + 1}" ] }
    distribution(rows(*items))

    assert_selector "svg rect", count: 10
    assert_selector "li", count: 10
    assert_selector "li:nth-child(10) .deck-distribution-swatch.deck-tone--1"
    assert_selector "li:nth-child(10) .deck-distribution-name", text: "Clã 10"
    assert_selector "li:nth-child(10) .visually-hidden", text: "cópia"
  end

  test "LAY-83 escapes the names and the legend holds no control" do
    distribution(rows([ "<b>x</b> & y", 1, 100.0 ]))

    assert_no_selector "li b"
    assert_selector ".deck-distribution-name", text: "<b>x</b> & y"
    assert_no_selector "input, button, a, label, [role=radiogroup]"
  end

  test "LAY-83 without rows it shows the empty text and no bar, and without a text it draws nothing" do
    distribution([], empty: "Nenhuma")

    assert_selector ".deck-distribution p.deck-distribution-empty", text: "Nenhuma"
    assert_no_selector "svg"
    assert_no_selector ".deck-detail-distribution"

    distribution([])
    assert_no_selector ".deck-distribution"
  end

  test "LAY-83 the block takes the place of the legend and the heading level is the one given" do
    render_inline(Components::DistributionComponent.new(title: "Tipos", rows: rows([ "Action", 1, 100.0 ]), bar_label: "B", heading: :h4)) { "<div class='pills'>pílulas</div>".html_safe }

    assert_selector ".deck-detail-distribution h4", text: "Tipos"
    assert_selector ".deck-detail-distribution .pills", text: "pílulas"
    assert_no_selector "ul.deck-distribution-legend"
    assert_raises(ArgumentError) { Components::DistributionComponent.new(title: "T", rows: [], bar_label: "B", heading: :h1) }
  end

  test "LAY-96 a note stays beside the title, outside the heading, and without it the markup has no heading wrapper" do
    distribution(rows([ "Ventrue", 2, 100.0 ]), note: "2 ocorrências · 100%")

    assert_selector ".deck-distribution-heading h3", text: "Cartas por clã", exact_text: true
    assert_selector ".deck-distribution-heading .deck-distribution-note", text: "2 ocorrências · 100%"

    distribution(rows([ "Ventrue", 2, 100.0 ]))

    assert_selector ".deck-distribution-heading", count: 0
    assert_selector ".deck-distribution-note", count: 0
  end
end
