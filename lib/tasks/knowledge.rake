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

  desc "Ingest the changed files of the source folder and bring the index up to date"
  task sync: :environment do
    result = Knowledge::Routine.new(trigger: "cli").call
    puts "já há uma execução em andamento" if result.busy
    result.runs.each do |run|
      puts "#{run.source.name}: #{I18n.t("import_runs.statuses.#{run.status}")}"
      puts run.messages_text if run.messages_text.present?
    end
    result.refused.each { |id, message| puts "recusado #{id}: #{message}" }
    result.unlisted.each { puts "sem manifesto: #{_1}" }
    exit 1 if result.runs.any?(&:failed?)
  end

  desc "Index the cards, rulings and TWDA decks of the database, and embed documents again after a model change"
  task index: :environment do
    report.call(Knowledge::Indexing.submit)
  end

  desc "Measure the retrieval over the golden set: bin/rails knowledge:evaluate [GOLDEN=/path.yml]"
  task evaluate: :environment do
    report = Evaluation::Retrieval.call(Evaluation::GoldenSet.load(ENV["GOLDEN"].presence || Evaluation::GoldenSet::DEFAULT_PATH))

    puts format("%-12s %4s %9s %12s %6s %8s", "categoria", "n", "Recall@#{report.k}", "Precision@#{report.k}", "MRR", "NDCG@#{report.k}")
    report.categories.each do |name, m|
      puts format("%-12s %4d %9.3f %12.3f %6.3f %8.3f", name, m.entries, m.recall, m.precision, m.mrr, m.ndcg)
    end
    puts "consultas degradadas: #{report.degraded}" if report.degraded.positive?
  end
end
