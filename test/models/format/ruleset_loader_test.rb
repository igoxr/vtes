require "test_helper"

class Format::RulesetLoaderTest < ActiveSupport::TestCase
  V1 = { "version" => 1, "effective_on" => "2026-12-27", "source_url" => "https://www.vekn.net/tournament-rules",
         "crypt_min" => 12, "library_min" => 60, "library_max" => 90, "crypt_group_span" => 2 }.freeze

  def standard(*versions) = { "slug" => "vekn-standard", "name" => "V:EKN Standard Constructed", "default" => true, "versions" => versions }

  def load_files(*files)
    Dir.mktmpdir do |dir|
      files.each { File.write(File.join(dir, "#{_1["slug"]}.yml"), _1.deep_dup.to_yaml) }
      Format::RulesetLoader.call(dir)
    end
  end

  def snapshot = [ Format.order(:id).map(&:attributes), Format::Ruleset.order(:id).map(&:attributes) ]

  test "FMT-14 loading unchanged files creates no format or ruleset" do
    load_files(standard(V1))
    before = snapshot

    assert_empty load_files(standard(V1))
    assert_equal before, snapshot
    Format::RulesetLoader.call
    assert_equal before, snapshot
  end

  test "FMT-15 a new version becomes current and the previous one is kept as it was" do
    previous = formats(:standard).current_ruleset
    before = previous.attributes.except("current", "updated_at")

    assert_equal [ formats(:standard) ], load_files(standard(V1, V1.merge("version" => 2, "library_max" => 100)))
    assert_equal 2, formats(:standard).reload.current_ruleset.version
    assert_equal 100, formats(:standard).current_ruleset.library_max
    assert_equal before, previous.reload.attributes.except("current", "updated_at")
    assert_not previous.current
  end

  test "FMT-15 editing a published version is refused and nothing is written" do
    before = snapshot

    assert_raises(Format::RulesetLoader::VersionChanged) { load_files(standard(V1.merge("library_max" => 100))) }
    assert_equal before, snapshot
  end

  test "FMT-30 a file alone adds a format that validates by its own limits" do
    limited = { "slug" => "limited", "name" => "Limited", "versions" => [ V1.merge("library_min" => 40, "crypt_group_span" => nil) ] }
    load_files(standard(V1), limited)

    format = Format.find_by!(slug: "limited")
    lines = [ Line.new(Card.new(kind: :crypt, name: "A", card_type: "Vampire", crypt_group: "1"), 6),
              Line.new(Card.new(kind: :crypt, name: "B", card_type: "Vampire", crypt_group: "7"), 6),
              Line.new(Card.new(kind: :library, name: "C", card_type: "Master"), 40) ]
    assert Deck::Legality.new(lines, ruleset: format.current_ruleset).legal?
    assert_not Deck::Legality.new(lines).legal?
    assert_equal formats(:standard), Format.default
  end

  Line = Data.define(:card, :quantity)
end
