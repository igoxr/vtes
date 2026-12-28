require "test_helper"

class Knowledge::DbUpScriptTest < ActiveSupport::TestCase
  include FakeCommandsHelper

  ABSENT = 'case "$1 $2" in "container inspect") exit 1;; esac'

  test "KNW-19 db-up starts a pgvector container with a named volume on the loopback port" do
    run = run_script("db-up", env: { "POSTGRES_PASSWORD" => "s3cret" }, fakes: { "docker" => ABSENT })

    assert run.success?, run.output
    create = run.calls.find { _1.start_with?("docker run") }
    assert_includes create, "-p 127.0.0.1:5433:5432"
    assert_includes create, "-v vtes_pgdata:/var/lib/postgresql/data"
    assert create.end_with?("pgvector/pgvector:pg17")
    assert_not_includes run.calls.join("\n"), "s3cret"
  end

  test "KNW-19 VTES_DB_PORT moves the published port" do
    run = run_script("db-up", env: { "POSTGRES_PASSWORD" => "x", "VTES_DB_PORT" => "6001" }, fakes: { "docker" => ABSENT })

    assert_includes run.calls.find { _1.start_with?("docker run") }, "-p 127.0.0.1:6001:5432"
  end

  test "KNW-19 an existing container is started, not created again" do
    run = run_script("db-up", env: { "POSTGRES_PASSWORD" => "x" })

    assert_includes run.calls, "docker start vtes-db"
    assert_empty run.calls.grep(/^docker run/)
  end
end
