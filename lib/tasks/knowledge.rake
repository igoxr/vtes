namespace :knowledge do
  usage = "uso: bin/rails knowledge:ingest DOC=rulebook|tournament_rules|judges_guide FILE=/caminho/documento.html"

  report = lambda do |run|
    puts "#{run.source.name}: #{I18n.t("import_runs.statuses.#{run.status}")}"
    puts run.messages_text if run.messages_text.present?
    run.counts.each { puts "  #{_1.name}: #{_1.value}" }
    exit 1 if run.failed?
  end

  desc "Index an official document from a local HTML file: #{usage}"
  task ingest: :environment do
    document = ENV["DOC"].to_s
    file = ENV["FILE"].to_s
    abort usage unless Knowledge::Ingestion::DOCUMENTS.key?(document) && file.present?

    report.call(Knowledge::Ingestion.submit(document, file))
  end

  desc "Index the cards, rulings and TWDA decks of the database, and embed documents again after a model change"
  task index: :environment do
    report.call(Knowledge::Indexing.submit)
  end
end
