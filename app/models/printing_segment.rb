class PrintingSegment < ApplicationRecord
  # Rarity codes of the VEKN Set column; any other non-empty code names a
  # precon or bundle. Meaning not confirmed by VEKN (design R4).
  RARITY_CODES = %w[C U R V].freeze

  belongs_to :printing

  def precon?
    code.present? && !RARITY_CODES.include?(code)
  end
end
