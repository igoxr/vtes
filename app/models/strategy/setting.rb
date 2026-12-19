class Strategy
  # The single row (id = 1) of global classification parameters.
  class Setting < ApplicationRecord
    def self.current = find_by(id: 1)
  end
end
