require "open3"

# Runs a bin/ script with stand-ins for docker and pg_dump on the PATH, so no test
# touches a container. Each call is logged as one line: "<command> <arguments>".
module FakeCommandsHelper
  Run = Data.define(:status, :output, :calls) do
    def success? = status.success?
  end

  def run_script(script, *args, env: {}, fakes: {})
    Dir.mktmpdir do |dir|
      log = File.join(dir, "calls")
      { "docker" => "exit 0", "pg_dump" => "exit 0" }.merge(fakes).each do |name, body|
        path = File.join(dir, name)
        File.write(path, "#!/usr/bin/env bash\nLOG='#{log}'\necho \"#{name} $*\" >> \"$LOG\"\n#{body}\n")
        File.chmod(0o755, path)
      end
      base = { "PATH" => "#{dir}:/usr/bin:/bin", "HOME" => dir }
      output, status = Open3.capture2e(base.merge(env), Rails.root.join("bin", script).to_s, *args,
                                       unsetenv_others: true)
      Run.new(status:, output:, calls: File.file?(log) ? File.readlines(log, chomp: true) : [])
    end
  end
end
