module Assistant
  class PurgeJob < ApplicationJob
    def perform = Retention.new.purge
  end
end
