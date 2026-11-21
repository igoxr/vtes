require "test_helper"
require "rake"

class CatalogImportTaskTest < ActiveSupport::TestCase
  setup do
    Rails.application.load_tasks unless Rake::Task.task_defined?("catalog:import")
    @task = Rake::Task["catalog:import"]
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

  test "valid file prints the pt-BR success message with the counts" do
    out, err, status = run_task(build_catalog_zip)

    assert_nil status
    assert_equal "", err
    lines = out.lines.map(&:chomp)
    assert_equal "Importação concluída: 6 cartas de cripta, 6 de biblioteca, 22 expansões e 29 impressões.", lines.first
    assert_includes lines, "Aviso: expansão XYZ sem opção canônica de filtro; visível apenas em ANY"
    assert_includes lines, "Aviso: segmento PX do V5 fora da lista; associado a 5TH20"
    assert_equal 12, Card.count
  end

  test "ZIP with an invalid meta ID names vteslibmeta.csv and the ID and exits with 1 (CAT-06)" do
    meta = catalog_fixture_entries["vteslibmeta.csv"] + "\"199999\",\"Ghost\",\"sabbat\"\n"
    out, err, status = run_task(build_catalog_zip("vteslibmeta.csv" => meta))

    assert_equal 1, status
    assert_equal "", out
    assert_equal [ "Importação rejeitada; o catálogo publicado não foi alterado.",
                   "Erro: vteslibmeta.csv, linha 7: ID 199999 não corresponde a uma carta de biblioteca" ],
                 err.lines.map(&:chomp).first(2)
    assert_equal 0, Card.count
  end

  test "without FILE prints the pt-BR usage message and exits with 1" do
    out, err, status = run_task(nil)

    assert_equal 1, status
    assert_equal "", out
    assert_equal "Uso: bin/rails catalog:import FILE=/caminho/vtescsv_utf8.zip\n", err
  end
end
