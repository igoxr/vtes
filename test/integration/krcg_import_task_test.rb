require "test_helper"
require "rake"

class KrcgImportTaskTest < ActiveSupport::TestCase
  setup do
    Rails.application.load_tasks unless Rake::Task.task_defined?("sources:import_krcg_cards")
    @task = Rake::Task["sources:import_krcg_cards"]
    @task.reenable
    @previous_file = ENV["FILE"]
    assert import_catalog_fixture.success?
  end

  teardown { ENV["FILE"] = @previous_file }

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

  test "SRC-07 the operator imports the vtes.json and reads the counts and warnings" do
    out, err, status = run_task(Rails.root.join("test/fixtures/files/krcg/vtes.json").to_s)

    assert_nil status
    assert_equal "", err
    assert_equal [ "Importação concluída: 2 cartas do arquivo no catálogo, 3 arbitragens e 2 traduções vigentes.",
                   "Aviso: ID 999999 não está no catálogo; arbitragens e traduções ignoradas" ], out.lines.map(&:chomp)
  end

  test "SRC-07 a missing file or FILE exits with 1" do
    out, err, status = run_task("/nonexistent/vtes.json")

    assert_equal [ "", 1 ], [ out, status ]
    assert_includes err, "arquivo /nonexistent/vtes.json não encontrado"

    @task.reenable
    _, err, status = run_task(nil)
    assert_equal [ "Uso: bin/rails sources:import_krcg_cards FILE=/caminho/vtes.json\n", 1 ], [ err, status ]
  end
end
