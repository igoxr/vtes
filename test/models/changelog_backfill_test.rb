require "test_helper"

# The history before 0.1.0, one section per delivery (.specs/features/changelog-backfill).
class ChangelogBackfillTest < ActiveSupport::TestCase
  DELIVERIES = [
    [ "0.0.17", "2026-12-27 16:39" ], [ "0.0.16", "2026-12-26 16:44" ], [ "0.0.15", "2026-12-19 21:48" ],
    [ "0.0.14", "2026-12-19 18:41" ], [ "0.0.13", "2026-12-19 13:45" ], [ "0.0.12", "2026-12-16 16:40" ],
    [ "0.0.11", "2026-12-15 15:04" ], [ "0.0.10", "2026-12-14 19:52" ], [ "0.0.9", "2026-12-14 04:00" ],
    [ "0.0.8", "2026-11-30 07:20" ], [ "0.0.7", "2026-11-29 07:32" ], [ "0.0.6", "2026-11-25 02:04" ],
    [ "0.0.5", "2026-11-24 22:12" ], [ "0.0.4", "2026-11-24 21:15" ], [ "0.0.3", "2026-11-22 18:52" ],
    [ "0.0.2", "2026-11-21 11:47" ], [ "0.0.1", "2026-11-20 23:06" ]
  ].freeze
  PUBLISHED_0_1_0 = "9fd5a0bd629a28d5bab9a0bcb4fd6c8d04cebdb4c4f4f519e6dd7c2dabd6865a"
  BACKFILL_ITEM = "O histórico de versões passa a mostrar também as entregas anteriores à 0.1.0, com a data de cada uma."

  setup do
    @text = Rails.root.join("CHANGELOG.md").read(encoding: Encoding::UTF_8)
    @versions = Changelog.new(@text).versions
    @backfill = @versions.select { _1.number.start_with?("0.0.") }
  end

  test "HIST-01 one section per delivery, in descending order, below 0.1.0" do
    numbers = @versions.map(&:number)
    assert_equal DELIVERIES.map(&:first), numbers.drop(numbers.index("0.1.0") + 1)
  end

  test "HIST-02 each delivery carries the date and time of its last visible commit" do
    assert_equal DELIVERIES, @backfill.map { [ _1.number, _1.published_at&.strftime(Changelog::DATE_FORMAT) ] }
  end

  test "HIST-03 each delivery section has one to six items" do
    assert_equal DELIVERIES.size, @backfill.size
    @backfill.each { assert_includes 1..6, _1.items.size, _1.number }
  end

  test "HIST-04 a security item never describes the flaw" do
    security = @backfill.flat_map(&:items).select { _1.group == "Segurança" }
    assert_not_empty security
    assert_equal [ "Reforço de segurança do sistema." ], security.map(&:text).uniq
  end

  test "HIST-05 the published 0.1.0 section is unchanged" do
    section = @text[/^## 0\.1\.0 .*?(?=^## 0\.0\.)/m].to_s.rstrip
    assert_equal PUBLISHED_0_1_0, Digest::SHA256.hexdigest(section)
  end

  test "HIST-07 version 0.1.1 announces the earlier history as an improvement" do
    release = @versions.find { _1.number == "0.1.1" }
    assert_includes release.items.map { [ _1.group, _1.text ] }, [ "Modificado", BACKFILL_ITEM ]
  end

  test "HIST-06 the guide records that 0.0.x sections are dated by commit and have no tag" do
    guide = Rails.root.join("docs/versioning.md").read(encoding: Encoding::UTF_8).squish
    assert_includes guide, "`0.0.1` a `0.0.17`"
    assert_includes guide, "leva a data do commit"
    assert_includes guide, "não têm tag"
  end
end
