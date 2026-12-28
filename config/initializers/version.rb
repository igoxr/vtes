# The running version, read once at boot: without a valid VERSION the app does not start (VER-01, VER-02).
module ApplicationVersion
  FORMAT = /\A(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)\z/

  def self.read(path)
    text = File.read(path).strip
    text.match?(FORMAT) ? text : raise(ArgumentError, "#{path}: #{text.inspect} is not an X.Y.Z version")
  end

  VERSION = read(Rails.root.join("VERSION")).freeze
end
