require "test_helper"

class Components::CardPreviewComponentTest < ViewComponent::TestCase
  Entry = Components::CardPreviewComponent::Entry

  def card = Card.new(id: 920_201, kind: :library, name: "Aid from Bats", card_type: "Combat")

  test "LAY-58 renders the closed panel with its close button and one template per entry" do
    render_inline Components::CardPreviewComponent.new(entries: [ Entry.new(id: "t-0", card:, types: [ "Combat" ], footer_label: "Cópias no deck", footer_value: 3) ])

    assert_selector "#card-preview[hidden][data-card-preview-target=panel]", visible: :all
    assert_selector "#card-preview button[aria-label='Fechar prévia'][data-action='card-preview#close']", visible: :all
    template = Nokogiri::HTML4.fragment(rendered_content).at_css("template#t-0")
    assert_equal [ "Combat", "Aid from Bats" ], template.css("p").map { _1.text.strip }
    assert_equal [ "Cópias no deck" ], template.css("dt").map(&:text)
    assert_equal [ "3" ], template.css("dd").map(&:text)
  end

  test "LAY-74 the footer and the panel id are the caller's, as in the suggestions list" do
    render_inline Components::CardPreviewComponent.new(id: "suggestion-preview",
      entries: [ Entry.new(id: "suggestion-preview-template-0", card:, types: [ "Combat" ], footer_label: "Presença TWDA", footer_value: "em 40% dos TWDA") ])

    assert_selector "#suggestion-preview[hidden]", visible: :all
    template = Nokogiri::HTML4.fragment(rendered_content).at_css("template#suggestion-preview-template-0")
    assert_equal [ "Presença TWDA" ], template.css("dt").map(&:text)
    assert_equal [ "em 40% dos TWDA" ], template.css("dd").map(&:text)
  end

  test "LAY-58 nothing is drawn without entries" do
    render_inline Components::CardPreviewComponent.new(entries: [])

    assert_empty rendered_content.strip
  end

  test "LAY-89 the panel keeps the preview open on pointer and focus and schedules the closing when both leave" do
    render_inline Components::CardPreviewComponent.new(entries: [ Entry.new(id: "t-0", card:, types: [ "Combat" ], footer_label: "Cópias no deck", footer_value: 3) ])

    assert_selector "#card-preview[data-action='mouseenter->card-preview#keep focusin->card-preview#keep mouseleave->card-preview#hide focusout->card-preview#hide']", visible: :all
  end
end
