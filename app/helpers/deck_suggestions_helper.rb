module DeckSuggestionsHelper
  # At least 2 and at most 4 decimals (the ordering keeps 4): 1,00 1,50 1,2345.
  def format_affinity_factor(factor)
    significant = BigDecimal(factor.to_s).round(4).to_s("F")[/\.(\d*?)0*\z/, 1].length
    number_with_precision(factor, precision: significant.clamp(2, 4))
  end
end
