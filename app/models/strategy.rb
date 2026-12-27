# A parametrizable deck strategy category (Bleed, Vote, Wall, Toolbox, Rush,
# Combo, or one an admin creates). Strategies are never deleted, only
# deactivated, so the seed never recreates one taken out of use.
class Strategy < ApplicationRecord
  KINDS = %w[score toolbox combo].freeze
  KEY_FORMAT = /\A[a-z][a-z0-9_]*\z/
  AUDITED = %w[key name kind active min_points ratio_threshold tie_break_position].freeze
  SCORE_PARAMETERS = %i[min_points ratio_threshold tie_break_position].freeze
  # The 4-byte integer columns of the configuration: beyond it the save raises (SRC-24).
  INTEGERS = (-(2**31)..(2**31) - 1)

  has_many :signals, class_name: "Strategy::Signal", inverse_of: :strategy, dependent: :destroy
  has_many :combo_signatures, class_name: "Strategy::ComboSignature", inverse_of: :strategy, dependent: :restrict_with_exception

  # New blank rows (no pattern) are ignored; an existing signal is only removed by _destroy.
  accepts_nested_attributes_for :signals, allow_destroy: true, reject_if: ->(attributes) { attributes["id"].blank? && attributes["pattern"].blank? }

  scope :active, -> { where(active: true) }
  scope :score, -> { where(kind: "score") }

  validates :key, :name, presence: true
  validates :kind, inclusion: { in: KINDS }

  # STRAT-26: what an admin submits, mirroring every database constraint so a
  # bad form is a 422 with field errors, never a 500. The seed skips them.
  with_options on: :admin do
    # "none" is the value of "Sem estratégia definida" in filters and corrections.
    validates :key, format: { with: KEY_FORMAT }, exclusion: { in: ->(_) { [ Correction::NONE ] } }, uniqueness: true
    validates :name, uniqueness: true
    validates :kind, uniqueness: { conditions: -> { where(kind: "toolbox") } }, if: -> { kind == "toolbox" }
    validates :min_points, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: INTEGERS.max }, if: :score?
    validates :ratio_threshold, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }, if: :score?
    validates :tie_break_position, numericality: { only_integer: true, greater_than_or_equal_to: INTEGERS.min, less_than_or_equal_to: INTEGERS.max },
                                   uniqueness: true, if: :score?
    validates(*SCORE_PARAMETERS, absence: true, unless: :score?)
    validate :key_unchanged, :kind_unchanged
  end

  def score? = kind == "score"

  # The flat values the configuration audit compares.
  def audit_snapshot
    attributes.slice(*AUDITED).merge(signals.sort_by(&:id).each_with_object({}) do |signal, fields|
      Signal::AUDITED.each { fields["signals.#{signal.id}.#{_1}"] = signal[_1] }
    end)
  end

  private
    def key_unchanged
      errors.add(:key, :immutable) if persisted? && key_changed?
    end

    def kind_unchanged
      errors.add(:kind, :immutable) if persisted? && kind_changed?
    end
end
