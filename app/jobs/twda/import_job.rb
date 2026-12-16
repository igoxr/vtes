module Twda
  class ImportJob < ApplicationJob
    def perform(run)
      return unless run.start!

      run.finish!(Importer.new(run.file_path.to_s).call)
    end
  end
end
