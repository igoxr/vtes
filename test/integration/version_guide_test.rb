require "test_helper"

class VersionGuideTest < ActiveSupport::TestCase
  test "VER-11 the guide lists the steps in order and gates the tag and the push on the owner" do
    guide = Rails.root.join("docs/versioning.md").read
    steps = [ "rebase", "bin/bump", "CHANGELOG.md", "Date a versão anterior", "bin/check-version --base main", "merge local",
              "exigem autorização nomeada do dono", "git tag -a", "git push origin main" ]
    positions = steps.map { guide.index(_1) }

    assert_equal [], steps.zip(positions).select { _2.nil? }.map(&:first)
    assert_equal positions.sort, positions
  end

  test "RSN-13 publishes the reasons as 0.6.1, with 0.6.0 dated by its tag" do
    versions = Changelog.read(Rails.root.join("CHANGELOG.md")).index_by(&:number)

    # No exact number or missing date: both change on the next bump.
    assert_operator Gem::Version.new(Rails.root.join("VERSION").read.strip), :>=, Gem::Version.new("0.6.1")
    assert_predicate versions.fetch("0.6.1").items, :any?
    assert_equal "2026-12-29 07:12", versions.fetch("0.6.0").published_at.strftime(Changelog::DATE_FORMAT)
  end
end
