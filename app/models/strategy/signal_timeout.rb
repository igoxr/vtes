class Strategy
  # A signal pattern ran past Config::REGEX_TIMEOUT on a card (SRC-23, SRC-26).
  class SignalTimeout < StandardError
    attr_reader :matcher

    def initialize(matcher)
      @matcher = matcher
      super("Strategy signal timed out: #{matcher.name}")
    end

    # "<strategy>: <pattern>"
    def signal_name = matcher.name
  end
end
