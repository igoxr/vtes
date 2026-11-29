require "test_helper"

class DeckSuggestionsHelperTest < ActionView::TestCase
  test "the factor keeps at least two decimals (V-01)" do
    assert_equal "1,00", format_affinity_factor(BigDecimal("1"))
    assert_equal "1,00", format_affinity_factor(1)
    assert_equal "1,50", format_affinity_factor(BigDecimal("1.5"))
    assert_equal "1,10", format_affinity_factor(BigDecimal("1.1000"))
    assert_equal "0,75", format_affinity_factor(BigDecimal("0.75"))
  end

  test "the factor shows three or four decimals when it has them, never more (G-04)" do
    assert_equal "1,125", format_affinity_factor(BigDecimal("1.1250"))
    assert_equal "1,2345", format_affinity_factor(BigDecimal("1.2345"))
    assert_equal "1,2346", format_affinity_factor(BigDecimal("1.23456"))
  end
end
