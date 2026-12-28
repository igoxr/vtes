require "test_helper"
require "open3"

# The scripts run from a copy inside a temporary repository, never against this one.
class VersionScriptsTest < ActiveSupport::TestCase
  GIT_ENV = { "GIT_DIR" => nil, "GIT_WORK_TREE" => nil, "GIT_INDEX_FILE" => nil,
              "GIT_CONFIG_GLOBAL" => File::NULL, "GIT_CONFIG_SYSTEM" => File::NULL,
              "GIT_AUTHOR_NAME" => "t", "GIT_AUTHOR_EMAIL" => "t@example.com",
              "GIT_COMMITTER_NAME" => "t", "GIT_COMMITTER_EMAIL" => "t@example.com" }.freeze

  setup do
    @root = Dir.mktmpdir
    @repo = File.join(@root, "repo")
    FileUtils.mkdir_p(File.join(@repo, "bin"))
    %w[bump check-version].each { FileUtils.cp(Rails.root.join("bin", _1), File.join(@repo, "bin", _1), preserve: true) }
    git "init", "--quiet", "--initial-branch=main"
    git "add", "bin"
    git "commit", "--quiet", "-m", "scripts"
  end

  teardown { FileUtils.remove_entry(@root) }

  def git(*args)
    out, status = Open3.capture2e(GIT_ENV, "git", *args, chdir: @repo)
    assert status.success?, out
    out
  end

  def run_script(name, *args)
    out, status = Open3.capture2e(GIT_ENV, RbConfig.ruby, File.join(@repo, "bin", name), *args, chdir: @root)
    [ status.success?, out ]
  end

  def version!(text) = File.write(File.join(@repo, "VERSION"), "#{text}\n")
  def version = File.read(File.join(@repo, "VERSION")).strip

  def commit_version(text)
    version!(text)
    git "add", "VERSION"
    git "commit", "--quiet", "-m", text
  end

  test "VER-05 bump writes the next number and zeroes the parts to its right" do
    { "patch" => "1.9.10", "minor" => "1.10.0", "major" => "2.0.0" }.each do |part, expected|
      version!("1.9.9")
      ok, out = run_script("bump", part)

      assert ok, out
      assert_equal expected, version, part
    end
  end

  test "VER-06 bump and check-version create no commit, tag or push" do
    remote = File.join(@root, "remote.git")
    git "init", "--quiet", "--bare", remote
    git "remote", "add", "origin", remote
    commit_version("1.0.0")
    before = git("rev-parse", "HEAD")

    assert run_script("bump", "patch").first
    assert run_script("check-version", "--base", "main").first
    assert run_script("check-version", "--tag", "v1.0.1").first

    assert_equal before, git("rev-parse", "HEAD")
    assert_empty git("tag")
    assert_empty git("ls-remote", "origin")
    assert_equal " M VERSION\n", git("status", "--porcelain")
  end

  test "VER-07 bump with a missing or unknown argument fails and leaves VERSION alone" do
    version!("1.2.3")
    [ [], [ "pre" ], [ "1.3.0" ], [ "patch", "minor" ] ].each do |args|
      assert_not run_script("bump", *args).first, args.inspect
      assert_equal "1.2.3", version
    end
  end

  test "VER-08 a VERSION numerically above the base passes, and so does a base without VERSION" do
    version!("0.1.0")
    ok, out = run_script("check-version", "--base", "main")
    assert ok, out

    commit_version("0.9.0")
    version!("0.10.0")
    ok, out = run_script("check-version", "--base", "main")
    assert ok, out
  end

  test "VER-09 an equal or lower VERSION and a missing ref fail with the reason" do
    commit_version("1.2.0")
    [ "1.2.0", "1.1.9" ].each do |text|
      version!(text)
      ok, out = run_script("check-version", "--base", "main")

      assert_not ok, text
      assert_match "não é maior que 1.2.0", out
    end

    version!("2.0.0")
    ok, out = run_script("check-version", "--base", "nope")
    assert_not ok
    assert_match "ref nope não encontrado", out
  end

  test "VER-10 only the tag v followed by VERSION passes" do
    version!("1.2.3")
    assert run_script("check-version", "--tag", "v1.2.3").first
    [ "1.2.3", "v1.2.4", "v1.2.3-rc1" ].each { assert_not run_script("check-version", "--tag", _1).first, _1 }
  end
end
