namespace :twda do
  desc "Import the KRCG TWDA JSON (the whole source): bin/rails twda:import FILE=/path/twda.json"
  task import: :environment do
    file = ENV["FILE"].presence
    unless file
      warn I18n.t("twda.import.usage")
      exit 1
    end

    result = nil
    ImportRun.track(source: "krcg_twda", trigger: "cli", path: file) { result = Twda::Importer.new(file).call }
    result.messages.each { |message| result.success? ? puts(message) : warn(message) }
    exit 1 unless result.success?
  end
end
