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
end
