require "test_helper"

class Knowledge::DocumentParserTest < ActiveSupport::TestCase
  def parsed = Knowledge::DocumentParser.call(file_fixture("knowledge/rulebook.html").read)

  test "KNW-01 splits by section and subsection, with the numbering as the hierarchy" do
    paths = parsed.sections.map(&:path)

    assert_equal [ [ "Invented Rulebook" ], [ "1. Introduction" ], [ "1. Introduction", "Object of the Game" ],
                   [ "2. Card Types", "CRYPT CARDS" ], [ "3. Bleeding" ], [ "3. Bleeding", "3.1. Deflection" ] ], paths
    assert_equal "Version 1.1, October 2023", parsed.version
  end

  test "KNW-01 leaves out the navigation and the scripts" do
    text = parsed.sections.map(&:text).join(" ")

    assert_no_match(/navigation|noise/, text)
    assert_match(/remove the pool of the prey/, text)
  end

  test "KNW-01 reads the date of the other two documents' versions" do
    { "Version updated 12th November 2026" => "tr", "Effective August 7, 2026" => "jg" }.each_key do |version|
      html = %(<div class="category-desc"><p>#{version} Guide</p><h1>1. One</h1><p>text</p></div>)

      result = Knowledge::DocumentParser.call(html)

      assert_equal version, result.version
      assert_equal [ [ "1. One" ] ], result.sections.map(&:path)
    end
  end
end
