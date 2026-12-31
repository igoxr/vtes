require "test_helper"

class Assistant::ExcerptsTest < ActiveSupport::TestCase
  def split(text) = Assistant::Excerpts.split(text)

  # Fifty lines of 100 characters: each excerpt holds five.
  def long_text(lines = 50) = (1..lines).map { |n| "linha #{n} ".ljust(100, "x") }.join("\n")

  test "ATT-11 cuts whole lines into excerpts of up to 600 characters with their line ranges" do
    excerpts = split(long_text(12))

    assert_equal [ [ 1, 5 ], [ 6, 10 ], [ 11, 12 ] ], excerpts.map { [ _1.first_line, _1.last_line ] }
    assert excerpts.all? { _1.text.length <= 600 }
    assert_equal long_text(12), excerpts.map(&:text).join("\n")
    assert_equal %w[A1 A2 A3], excerpts.map(&:id)
  end

  test "ATT-11 slices a line longer than an excerpt and keeps its line number" do
    excerpts = split("curta\n#{"y" * 1500}\nfim")

    assert_equal [ [ 1, 1 ], [ 2, 2 ], [ 2, 2 ], [ 2, 3 ] ], excerpts.map { [ _1.first_line, _1.last_line ] }
    assert excerpts.all? { _1.text.length <= 600 }
    assert_equal 1500, excerpts.sum { _1.text.count("y") }
  end

  test "ATT-13 sends the first and the last excerpt and as many others as fit, in line order" do
    excerpts = split(long_text)
    picked = Assistant::Excerpts.pick(excerpts, [ "nada" ], room: 2000)

    assert_equal [ excerpts.first.id, excerpts.last.id ], [ picked.first.id, picked.last.id ]
    assert_equal picked.sort_by(&:index), picked
    assert_operator picked.size, :>, 2
    assert_operator picked.sum { Assistant::Excerpts.cost(_1) }, :<=, 2000
    assert_equal excerpts, Assistant::Excerpts.pick(excerpts, [ "nada" ], room: 100_000)
  end

  test "ATT-13 a file of one excerpt is sent once, and no room for both ends gives nothing" do
    assert_equal %w[A1], Assistant::Excerpts.pick(split("um"), [ "um" ], room: 100).map(&:id)
    assert_nil Assistant::Excerpts.pick(split(long_text), [ "x" ], room: 700)
  end
end
