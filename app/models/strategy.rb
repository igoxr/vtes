# A parametrizable deck strategy category (Bleed, Vote, Wall, Toolbox, Rush,
# Combo, or one an admin creates). Strategies are never deleted, only
# deactivated, so the seed never recreates one taken out of use.
class Strategy < ApplicationRecord
  KINDS = %w[score toolbox combo].freeze

  has_many :signals, class_name: "Strategy::Signal", inverse_of: :strategy, dependent: :destroy
  has_many :combo_signatures, class_name: "Strategy::ComboSignature", inverse_of: :strategy, dependent: :restrict_with_exception

  scope :active, -> { where(active: true) }
  scope :score, -> { where(kind: "score") }

  validates :key, :name, presence: true
  validates :kind, inclusion: { in: KINDS }
end
