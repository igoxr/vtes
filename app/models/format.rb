# A deck construction format. Its limits live in the current ruleset (FMT-01).
class Format < ApplicationRecord
  has_many :rulesets, class_name: "Format::Ruleset", dependent: :restrict_with_exception
  has_one :current_ruleset, -> { where(current: true) }, class_name: "Format::Ruleset"

  def self.default = find_by(default_format: true)
end
