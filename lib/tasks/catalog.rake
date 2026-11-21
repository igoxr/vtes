namespace :catalog do
  desc "Import the official VEKN card ZIP: bin/rails catalog:import FILE=/path/vtescsv_utf8.zip"
  task import: :environment do
    file = ENV["FILE"].presence
    unless file
      warn I18n.t("catalog.import.usage")
      exit 1
    end

    result = Catalog::Importer.new(file).call
    result.messages.each { |message| result.success? ? puts(message) : warn(message) }
    exit 1 unless result.success?
  end
end
