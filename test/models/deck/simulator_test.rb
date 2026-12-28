require "test_helper"

class Deck::SimulatorTest < ActiveSupport::TestCase
  Line = Struct.new(:card, :quantity)

  def library_line(id, quantity) = Line.new(Card.new(id:, kind: "library", name: "Library #{id}"), quantity)

  test "SIM-02 returns the estimate together with the exact value" do
    lines = [ library_line(1, 12), library_line(2, 78) ]
    estimate = Deck::Simulator.new(lines, seed: 1, samples: 10_000)
      .draw_probability(section: "library", card_ids: Set[1], at_least: 1, draws: 7)

    no_copy = (0...7).reduce(1r) { |p, i| p * Rational(78 - i, 90 - i) }
    assert_in_delta 1 - no_copy, estimate.exact, 1e-12
    assert_in_delta estimate.exact, estimate.monte_carlo, 0.02
  end

  test "SIM-11 is zero in both values when k exceeds the copies" do
    estimate = Deck::Simulator.new([ library_line(1, 2), library_line(2, 10) ], seed: 1, samples: 1_000)
      .draw_probability(section: "library", card_ids: Set[1], at_least: 3, draws: 7)

    assert_equal [ 0.0, 0.0 ], [ estimate.monte_carlo, estimate.exact ]
  end
end
