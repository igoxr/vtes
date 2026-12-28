module Knowledge
  # The scheduled and chained execution of the routine (AD-078).
  class SyncJob < ApplicationJob
    def perform(chained: false)
      Routine.new(trigger: "scheduled", chained:).call
    end
  end
end
