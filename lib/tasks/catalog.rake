namespace :catalog do
  desc "Import the official VEKN card ZIP: bin/rails catalog:import FILE=/path/vtescsv_utf8.zip"
  task import: :environment do
    file = ENV["FILE"].presence
    unless file
      warn I18n.t("catalog.import.usage")
      exit 1
    end

    result = nil
    ImportRun.track(source: "vekn_cards", trigger: "cli", path: file) { result = Catalog::Importer.new(file).call }
    result.messages.each { |message| result.success? ? puts(message) : warn(message) }
    exit 1 unless result.success?
  end

  desc "Copy the missing card images from static.krcg.org: bin/rails catalog:card_images [FORCE=1]"
  task card_images: :environment do
    result = Catalog::CardImageDownload.new(force: ENV["FORCE"] == "1").call
    puts I18n.t("catalog.card_images.summary", downloaded: result.downloaded, existing: result.existing, failures: result.failures.size)
    result.failures.each { |failure| warn I18n.t("catalog.card_images.failure", failure:) }
    exit 1 unless result.success?
  end
end
