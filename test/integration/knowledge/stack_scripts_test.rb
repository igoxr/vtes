require "test_helper"

class Knowledge::StackScriptsTest < ActiveSupport::TestCase
  include FakeCommandsHelper

  SECRETS = { "RAILS_MASTER_KEY" => "master-secret", "POSTGRES_PASSWORD" => "db-secret" }.freeze
  # A database with tables, and containers that do not exist yet.
  docker = lambda do |tables|
    <<~SH
      case "$*" in
        "container inspect"*) exit 1 ;;
        *"FROM pg_database"*) echo 1 ;;
        *"count(*)"*) echo #{tables} ;;
        "network inspect -f"*) echo "" ;;
      esac
      exit 0
    SH
  end
  EMPTY = docker.call(0)
  POPULATED = docker.call(12)
  PG_DUMP = 'echo "source $PGHOST:$PGPORT $PGUSER" >> "$LOG"'.freeze

  def stack(*args, env: SECRETS, tables: POPULATED)
    run_script("stack", *args, env:, fakes: { "docker" => tables })
  end

  def published(run) = run.calls.flat_map { _1.scan(/ -p (\S+)/).flatten }

  test "KNW-20 db-copy dumps the host's vtes_development and loads it into the container, only reading it" do
    run = run_script("db-copy", env: { "PGHOST" => "127.0.0.1", "PGPORT" => "5433" },
                                fakes: { "docker" => EMPTY, "pg_dump" => PG_DUMP })

    assert run.success?, run.output
    assert_includes run.calls, "source /var/run/postgresql:5432 postgres"
    dump = run.calls.grep(/^pg_dump/).sole
    assert dump.end_with?("vtes_development")
    assert_not_includes dump, "--table"
    assert_match(/^docker exec -i vtes-db psql -U postgres -d vtes_development .*--single-transaction/, run.calls.last)
    assert_empty run.calls.grep(/^(psql|dropdb|createdb|pg_restore)/)
  end

  test "KNW-20 db-copy takes the target database as argument" do
    run = run_script("db-copy", "vtes_production", fakes: { "docker" => EMPTY })

    assert run.success?, run.output
    assert_includes run.calls.last, "-d vtes_production"
  end

  test "KNW-20 a failing dump loads nothing" do
    run = run_script("db-copy", fakes: { "docker" => EMPTY, "pg_dump" => "exit 1" })

    assert_not run.success?
    assert_empty run.calls.grep(/^docker exec -i/)
  end

  test "KNW-29 a target that already has tables is left unchanged" do
    run = run_script("db-copy", fakes: { "docker" => POPULATED })

    assert_not run.success?
    assert_match "já tem tabelas", run.output
    assert_empty run.calls.grep(/^pg_dump|^docker exec -i|createdb|DROP/)
  end

  test "KNW-22 the stack starts database, Ollama and the application on one network with named volumes" do
    run = stack("up")

    assert run.success?, run.output
    calls = run.calls.join("\n")
    assert_includes calls, "docker network connect vtes-net vtes-db"
    assert_includes calls, "docker network connect vtes-net vtes-ollama"
    assert_match(/^docker build -t vtes /, calls)
    web = run.calls.find { _1.start_with?("docker run -d --name vtes-web") }
    [ "--network vtes-net", "-v vtes_storage:/rails/storage", "PGHOST=vtes-db", "PGUSER=postgres",
      "KNOWLEDGE_OLLAMA_URL=http://vtes-ollama:11434", "SOLID_QUEUE_IN_PUMA=true" ].each { assert_includes web, _1 }
    assert_includes calls, "-v vtes_pgdata:/var/lib/postgresql/data"
    assert_includes calls, "-v vtes_ollama:/root/.ollama"
  end

  test "KNW-22 every KNOWLEDGE_ variable set reaches the application" do
    web = stack("up", env: SECRETS.merge("KNOWLEDGE_EMBEDDING_MODEL" => "other:1b")).calls.grep(/--name vtes-web/).sole

    assert_includes web, "-e KNOWLEDGE_EMBEDDING_MODEL"
  end

  test "ING-27 the host's source folder path does not reach the application" do
    web = stack("up", env: SECRETS.merge("KNOWLEDGE_SOURCES_DIR" => "/home/x/sources", "KNOWLEDGE_SYNC_BUDGET_MINUTES" => "5"))
          .calls.grep(/--name vtes-web/).sole

    assert_not_includes web, "KNOWLEDGE_SOURCES_DIR"
    assert_includes web, "-e KNOWLEDGE_SYNC_BUDGET_MINUTES"
  end

  test "KNW-22 an empty production database stops the stack before the application creates tables" do
    run = stack("up", tables: EMPTY)

    assert_not run.success?
    assert_match "bin/db-copy vtes_production", run.output
    assert_empty run.calls.grep(/vtes-web|docker build/)
    assert stack("up", "--empty", tables: EMPTY).success?
  end

  test "KNW-22 the application reads a database password with YAML characters as it is" do
    before = ENV["PGPASSWORD"]
    [ "@at", "!bang", "*star", "%percent", "a #b", "a: b", "0123", "quo\"te" ].each do |password|
      ENV["PGPASSWORD"] = password
      config = YAML.safe_load(ERB.new(Rails.root.join("config/database.yml").read).result, aliases: true)

      assert_equal password, config.dig("production", "primary", "password")
    end
  ensure
    ENV["PGPASSWORD"] = before
  end

  test "KNW-23 every published port is on the loopback" do
    ports = published(stack("up"))

    assert_equal 3, ports.size
    assert ports.all? { _1.start_with?("127.0.0.1:") }, ports.inspect
  end

  test "KNW-24 a missing secret stops the stack before any container, and no value is written anywhere" do
    SECRETS.each_key do |name|
      run = stack("up", env: SECRETS.except(name))

      assert_not run.success?, name
      assert_match name, run.output
      assert_empty run.calls, name
    end
    calls = stack("up").calls.join("\n")
    assert_not_includes calls, "master-secret"
    assert_not_includes calls, "db-secret"
    assert_no_match(/(RAILS_MASTER_KEY|POSTGRES_PASSWORD|PGPASSWORD)=\S/, Rails.root.join("Dockerfile").readlines.grep_v(/^\s*#/).join)
  end

  test "KNW-25 taking the stack down removes the containers and keeps the volumes" do
    run = stack("down", env: {})

    assert run.success?, run.output
    assert_includes run.calls, "docker rm -f vtes-web vtes-db vtes-ollama"
    assert_empty run.calls.grep(/volume|rm .*-v\b|--volumes/)
  end

  test "KNW-26 the deploy declares database and Ollama accessories with the scripts' images and no published port" do
    deploy = YAML.safe_load(ERB.new(Rails.root.join("config/deploy.yml").read).result)
    accessories = deploy.fetch("accessories")

    assert_includes Rails.root.join("bin/db-up").read, accessories.dig("db", "image")
    assert_includes Rails.root.join("bin/ollama-up").read, accessories.dig("ollama", "image")
    accessories.each_value { assert_not _1.key?("port") }
    assert_equal [ "vtes-db", "http://vtes-ollama:11434" ], deploy.dig("env", "clear").values_at("PGHOST", "KNOWLEDGE_OLLAMA_URL")
  end

  test "KNW-27 the model script pulls the configured model into the Ollama volume" do
    assert_includes run_script("ollama-pull").calls, "docker exec vtes-ollama ollama pull qwen3-embedding:4b"
    run = run_script("ollama-pull", env: { "KNOWLEDGE_EMBEDDING_MODEL" => "other:1b" })

    assert_includes run.calls, "docker exec vtes-ollama ollama pull other:1b"
  end

  test "KNW-27 no other script downloads a model" do
    scripts = Rails.root.glob("bin/*").select(&:file?)

    assert_equal [ "ollama-pull" ], scripts.select { _1.read.match?(/ollama (pull|run)\b/) }.map { _1.basename.to_s }
  end
end
