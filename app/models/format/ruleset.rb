class Format
  # One immutable version of a format's limits.
  class Ruleset < ApplicationRecord
    self.table_name = "rulesets"

    belongs_to :format

    def library_range = library_min..library_max
  end
end
