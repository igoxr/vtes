namespace :sources do
  desc "Import rulings and translations from the KRCG vtes.json: bin/rails sources:import_krcg_cards FILE=/path/vtes.json"
  task import_krcg_cards: :environment do
    file = ENV["FILE"].presence
    unless file
      warn I18n.t("sources.krcg_cards.usage")
      exit 1
    end

    result = nil
    ImportRun.track(source: "krcg_vtes", trigger: "cli", path: file) { result = Sources::KrcgCardsImporter.new(file).call }
    result.messages.each { |message| result.success? ? puts(message) : warn(message) }
    exit 1 unless result.success?
  end
end
