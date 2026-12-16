# Gives each test its own import_runs directory, so parallel workers never touch
# each other's uploaded files and nothing is left behind.
module ImportRunStorageHelper
  def self.included(base)
    base.setup do
      @import_runs_dir_was = Rails.configuration.x.import_runs_dir
      Rails.configuration.x.import_runs_dir = Pathname(Dir.mktmpdir("import_runs"))
    end
    base.teardown do
      FileUtils.remove_entry(Rails.configuration.x.import_runs_dir)
      Rails.configuration.x.import_runs_dir = @import_runs_dir_was
    end
  end

  def twda_upload(name = "twda_sample.json")
    Rack::Test::UploadedFile.new(file_fixture(name).to_s, "application/json")
  end
end
