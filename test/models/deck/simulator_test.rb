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
  test "SIM-01 gives identical results for the same contents, seed and samples, in any line order" do
    lines = [ library_line(3, 5), library_line(1, 12), library_line(2, 73) ]
    run = ->(order) do
      Deck::Simulator.new(order, seed: 99, samples: 5_000).draw_probability(section: "library", card_ids: Set[1, 3], at_least: 2, draws: 7)
    end

    assert_equal run.(lines), run.(lines.reverse)
    assert_equal run.(lines), run.(lines.shuffle(random: Random.new(4)))
  end

  test "SIM-09 stays within the default tolerance of the exact value in the reference cases" do
    tolerance = Deck::SimulationSettings.from_env({}).tolerance_points / 100.0

    [ [ 12, 90, 7, 1 ], [ 16, 90, 7, 2 ], [ 4, 12, 4, 1 ], [ 45, 90, 7, 4 ] ].each do |copies, size, draws, k|
      estimate = Deck::Simulator.new([ library_line(1, copies), library_line(2, size - copies) ], seed: 3, samples: 10_000)
        .draw_probability(section: "library", card_ids: Set[1], at_least: k, draws:)

      assert_in_delta estimate.exact, estimate.monte_carlo, tolerance, "#{copies}/#{size} n=#{draws} k=#{k}"
    end
  end
  def crypt_line(id, capacity, quantity) = Line.new(Card.new(id:, kind: "crypt", name: "Crypt #{id}", capacity:), quantity)

  test "SIM-06 gives average and chance per capacity, checked against hand calculation" do
    # 12 vampires, 3 of capacity 3 and 9 of capacity 7; 4 drawn.
    distribution = Deck::Simulator.new([ crypt_line(1, 7, 9), crypt_line(2, 3, 3) ], seed: 5, samples: 10_000).crypt_capacity_distribution

    assert_equal [ 3, 7 ], distribution.keys
    assert_in_delta 1.0, distribution[3].average_exact, 1e-12
    assert_in_delta 3.0, distribution[7].average_exact, 1e-12
    # P(no capacity 3) = C(9,4)/C(12,4) = 126/495
    assert_in_delta 1 - 126.0 / 495, distribution[3].chance_exact, 1e-12
    distribution.each_value do |row|
      assert_in_delta row.average_exact, row.average, 0.05
      assert_in_delta row.chance_exact, row.chance, 0.02
    end
  end

  test "SIM-18 counts cards without capacity in their own row, last" do
    distribution = Deck::Simulator.new([ crypt_line(1, nil, 4), crypt_line(2, 8, 4) ], seed: 5, samples: 1_000).crypt_capacity_distribution

    assert_equal [ 8, nil ], distribution.keys
  end
end
