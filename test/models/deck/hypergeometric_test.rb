require "test_helper"

class Deck::HypergeometricTest < ActiveSupport::TestCase
  test "SIM-02 gives the exact chance, checked against hand calculation" do
    # 4 cards, 2 marked, 2 draws: P(>=1) = 1 - C(2,2)/C(4,2) = 5/6
    assert_in_delta 5.0 / 6, Deck::Hypergeometric.at_least(population: 4, successes: 2, draws: 2, at_least: 1), 1e-12
    assert_in_delta 1.0 / 6, Deck::Hypergeometric.at_least(population: 4, successes: 2, draws: 2, at_least: 2), 1e-12
  end

  test "SIM-11 is zero when more cards are asked than there are copies" do
    assert_equal 0.0, Deck::Hypergeometric.at_least(population: 90, successes: 3, draws: 7, at_least: 4)
  end
end
