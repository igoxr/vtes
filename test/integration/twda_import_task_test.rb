require "test_helper"
require "rake"

class TwdaImportTaskTest < ActiveSupport::TestCase
  setup do
    Rails.application.load_tasks unless Rake::Task.task_defined?("twda:import")
    @task = Rake::Task["twda:import"]
    @task.reenable
    @previous_file = ENV["FILE"]
  end

  teardown { ENV["FILE"] = @previous_file }

  # Runs the task in-process and returns [stdout, stderr, exit status or nil].
  def run_task(file)
    ENV["FILE"] = file
    status = nil
    out, err = capture_io do
      @task.invoke
    rescue SystemExit => e
      status = e.status
    end
    [ out, err, status ]
  end

  def twda_rows = [ Twda::Deck.count, Twda::Event.count, Twda::Country.count, Twda::DeckCard.count ]

  test "the sample prints the exact pt-BR summary with the counts on stdout (TWDA-10, TWDA-04)" do
    Card.create!(id: 100001, kind: "library", name: ".44 Magnum", card_type: "Equipment")

    out, err, status = run_task(file_fixture("twda_sample.json").to_s)

    assert_nil status
    assert_equal "", err
    lines = out.lines.map(&:chomp)
    assert_equal "Importação concluída: 8 decks, 8 eventos, 4 países e 312 linhas (2 resolvidas, 310 não resolvidas); 0 decks removidos.",
                 lines.first
    # 258 distinct unresolved IDs: the first 50 by ID are printed, then the rest is counted.
    assert_equal "Aviso: carta 100032 (AK-47) não existe no catálogo; 1 linha(s) sem vínculo", lines.second
    assert_equal 1 + 50 + 1, lines.size
    assert_equal "Aviso: e mais 208 cartas não resolvidas", lines.last
    assert_equal [ 8, 8, 4, 312 ], twda_rows
  end

  test "without FILE prints the pt-BR usage on stderr and exits with 1" do
    out, err, status = run_task(nil)

    assert_equal 1, status
    assert_equal "", out
    assert_equal "#{I18n.t('twda.import.usage')}\n", err
    assert_match(/\AUso: bin\/rails twda:import FILE=/, err)
  end

  test "invalid JSON prints the identified pt-BR error, exits with 1 and keeps the base (TWDA-02, TWDA-04)" do
    run_task(file_fixture("twda_sample.json").to_s)
    before = twda_rows
    @task.reenable
    file = Tempfile.new([ "twda", ".json" ])
    file.write("{ not json")
    file.flush

    out, err, status = run_task(file.path)

    assert_equal 1, status
    assert_equal "", out
    lines = err.lines.map(&:chomp)
    assert_equal "Importação rejeitada; os dados TWDA publicados não foram alterados.", lines.first
    assert_match(/\AErro: JSON inválido: /, lines.second)
    assert_equal before, twda_rows
  ensure
    file&.close!
  end

  test "STRAT-08 the twda:import task stores the automatic category computed from the current catalog" do
    reset_strategy_config!
    Card.create!(id: 900_001, kind: "library", name: "Voter", card_type: "Political Action")
    data = JSON.parse(file_fixture("twda_sample.json").read)
    data["10009"]["cards"] = [ { "id" => 900_001, "printed_name" => "Voter", "unicity_suffix" => "", "suffix" => "", "count" => 12,
                                 "kind" => "Library", "types" => [ "Political Action" ], "comment" => "" } ]
    file = Tempfile.new([ "twda", ".json" ])
    file.write(JSON.generate(data))
    file.flush

    _, err, status = run_task(file.path)

    assert_nil status
    assert_equal "", err
    assert_equal strategy("vote"), Twda::Deck.find_by!(external_id: "10009").auto_strategy
  ensure
    file&.close!
  end

  test "SRC-06 twda:import records a command line run with source, hash, counts and messages" do
    file = file_fixture("twda_sample.json")

    run_task(file.to_s)

    run = ImportRun.sole
    assert_equal [ "krcg_twda", "cli", "succeeded", nil ], [ run.source.slug, run.trigger, run.status, run.user ]
    assert_equal Digest::SHA256.file(file).hexdigest, run.file_hash
    assert_equal 8, run.counts.find_by!(name: "decks").value
    assert_includes run.messages_text, "Importação concluída: 8 decks"
  end
end
