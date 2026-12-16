require "test_helper"
require "rake"

class UsersRoleTasksTest < ActiveSupport::TestCase
  setup do
    Rails.application.load_tasks unless Rake::Task.task_defined?("users:grant_role")
    @previous = ENV.to_h.slice("EMAIL", "ROLE")
  end

  teardown do
    %w[EMAIL ROLE].each { |key| ENV[key] = @previous[key] }
  end

  # Runs the task in-process and returns [stdout, stderr, exit status or nil].
  def run_task(name, email:, role:)
    ENV["EMAIL"] = email
    ENV["ROLE"] = role
    Rake::Task[name].reenable
    status = nil
    out, err = capture_io do
      Rake::Task[name].invoke
    rescue SystemExit => e
      status = e.status
    end
    [ out, err, status ]
  end

  test "grant_role gives an existing user admin or moderator, repeating changes nothing (TAI-15)" do
    user = users(:one)

    out, err, status = run_task("users:grant_role", email: " One@Example.com ", role: "admin")
    assert_nil status
    assert_equal "", err
    assert_equal "Papel admin concedido a one@example.com.\n", out
    assert user.role?(:admin)

    out, = run_task("users:grant_role", email: "one@example.com", role: "admin")
    assert_equal "one@example.com já tem o papel admin.\n", out
    assert_equal 1, user.user_roles.count

    run_task("users:grant_role", email: "one@example.com", role: "moderator")
    assert user.role?(:moderator)
  end

  test "revoke_role removes the role and is idempotent (TAI-15)" do
    users(:one).grant_role!("admin")

    out, _err, status = run_task("users:revoke_role", email: "one@example.com", role: "admin")
    assert_nil status
    assert_equal "Papel admin revogado de one@example.com.\n", out
    assert_not users(:one).role?(:admin)

    out, = run_task("users:revoke_role", email: "one@example.com", role: "admin")
    assert_equal "one@example.com não tem o papel admin.\n", out
  end

  test "an unknown role, an unknown user or missing arguments exit 1 and store nothing (TAI-15)" do
    out, err, status = run_task("users:grant_role", email: "one@example.com", role: "owner")
    assert_equal [ 1, "", "Papel owner inválido; use admin ou moderator.\n" ], [ status, out, err ]

    _out, err, status = run_task("users:grant_role", email: "ghost@example.com", role: "admin")
    assert_equal [ 1, "Usuário ghost@example.com não encontrado.\n" ], [ status, err ]

    _out, err, status = run_task("users:grant_role", email: nil, role: "admin")
    assert_equal 1, status
    assert_match(/\AUso: bin\/rails users:grant_role /, err)

    _out, _err, status = run_task("users:revoke_role", email: "one@example.com", role: nil)
    assert_equal 1, status

    assert_equal 0, UserRole.count
    assert_equal 0, Role.count
  end
end
