require "test_helper"

class Components::IconComponentTest < ViewComponent::TestCase
  ICONS = Rails.root.join("app/assets/icons")
  # The action → icon catalog of the design (TAI-29, Q23 = A, Q24 = B).
  CATALOG = %w[upload download search eraser box-arrow-in-right person-plus envelope key plus-lg check-lg
               check2-circle pencil trash x-lg arrow-left arrow-clockwise arrow-left-right copy person
               style-profile log-out book-half layers gear inventory
               arrow-down box-arrow-up-right eye dash-lg trophy chevron-left chevron-down arrow-repeat lock tag
               arrow-up three-dots-vertical sparkles].freeze

  test "every icon file is a single inline-safe svg (TAI-29)" do
    files = ICONS.glob("*.svg")

    assert_equal CATALOG.sort, files.map { _1.basename(".svg").to_s }.sort
    files.each do |file|
      doc = Nokogiri::XML(file.read) { _1.strict }
      name = file.basename.to_s

      assert_equal "svg", doc.root.name, name
      assert_equal 1, doc.xpath("//*[local-name()='svg']").size, name
      assert_empty doc.xpath("//*[local-name()='script' or local-name()='foreignObject' or local-name()='style']"), name
      attributes = doc.xpath("//@*")
      assert_empty attributes.select { _1.name.downcase.start_with?("on") }, name
      assert_empty attributes.select { _1.name.end_with?("href") && !_1.value.start_with?("#") }, name
      assert_empty attributes.select { %w[class width height].include?(_1.name) }, name
      assert doc.root["viewBox"].present?, name
      assert_no_match(/\bnone\b/, file.read, "#{name}: a signed-in page must not carry the word none (STY-08)")
    end
    assert_includes ICONS.join("LICENSE-bootstrap-icons.txt").read, "The MIT License (MIT)"
  end

  test "an icon renders inline, decorative and in currentColor at the given size (TAI-29)" do
    render_inline Components::IconComponent.new(:upload)

    svg = Nokogiri::XML(rendered_content) { _1.strict }.root
    assert_equal [ "icon icon-upload", "16", "16", "true", "false", "currentColor", "0 0 16 16" ],
                 [ "class", "width", "height", "aria-hidden", "focusable", "fill", "viewBox" ].map { svg[_1] }

    render_inline Components::IconComponent.new("log-out", size: 24)

    svg = Nokogiri::XML(rendered_content) { _1.strict }.root
    assert_equal [ "icon icon-log-out", "24", "24", "true", "currentColor" ], [ "class", "width", "height", "aria-hidden", "stroke" ].map { svg[_1] }
    assert_equal "", svg.text
  end

  test "an unknown name or a path outside the icon folder raises (TAI-29)" do
    assert_raises(ArgumentError) { Components::IconComponent.new(:nope) }
    assert_raises(ArgumentError) { Components::IconComponent.new("../images/watermark") }
    assert_raises(ArgumentError) { Components::IconComponent.new("LICENSE-bootstrap-icons") }
  end
end
