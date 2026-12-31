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

  def with_lines(**marked) = (1..50).map { |n| (marked[:"l#{n}"] || "linha neutra #{n} ").ljust(100, "x") }.join("\n")

  test "ATT-12 ranks by the words of the question and of the English query, ignoring case and accents" do
    excerpts = split(with_lines(l23: "o BLOQUEIO do ancião ", l37: "bleed with Govern the Unaligned "))

    ranked = Assistant::Excerpts.rank(excerpts, [ "houve bloqueio do anciao?", "bleed govern" ])

    assert_equal [ 5, 8 ], ranked.first(2).map(&:index).sort
    picked = Assistant::Excerpts.pick(excerpts, [ "bloqueio ancião", "bleed govern" ], room: 2100)
    assert_equal %w[A1 A5 A8 A10], picked.map(&:id)
  end

  test "ATT-12 never calls the embedding model" do
    embeddings = Ai::Embeddings.method(:current)
    Ai::Embeddings.define_singleton_method(:current) { |**| raise "embedding chamado" }

    assert Assistant::Excerpts.rank(split("bleed"), [ "bleed" ]).any?
  ensure
    Ai::Embeddings.define_singleton_method(:current, embeddings)
  end

  test "ATT-14 with no matching word sends excerpts from along the file" do
    excerpts = split(long_text(100))
    picked = Assistant::Excerpts.pick(excerpts, [ "zzqx" ], room: 3200).map(&:index)

    assert_equal [ 1, 20 ], picked.values_at(0, -1)
    assert_operator picked.size, :>=, 4
    assert_operator picked.each_cons(2).map { _2 - _1 }.max, :<=, 8
  end

  test "ATT-33 shows the recorded lines even when today's cut differs" do
    sent = [ { "id" => "A1", "lines" => [ 2, 3 ] }, { "id" => "A9", "lines" => [ 1, 1 ] } ]

    assert_equal [ "b\nc", "a" ], Assistant::Excerpts.shown("a\nb\nc", sent).map { _1["text"] }
  end
end
