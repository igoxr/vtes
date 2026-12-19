class Strategy
  # An immutable snapshot of the active configuration, read once per
  # classification operation (STRAT-01). Without the settings row (a database
  # the seed has not reached yet) nothing qualifies and every deck classifies
  # as "Sem estratégia definida".
  class Config
    REGEX_TIMEOUT = 0.1

    ScoreRule = Data.define(:strategy, :min_points, :ratio_threshold, :tie_break_position, :matchers)

    # A signal compiled once: a case-insensitive regex over the card text, or a
    # case-insensitive substring of the card type.
    Matcher = Data.define(:source, :pattern, :weight) do
      def self.build(signal)
        pattern = if signal.source == "text"
          Regexp.new(signal.pattern, Regexp::IGNORECASE, timeout: REGEX_TIMEOUT)
        else
          signal.pattern.downcase
        end
        new(source: signal.source, pattern:, weight: signal.weight)
      end

      def match?(fact)
        source == "text" ? pattern.match?(fact.text) : fact.card_type.downcase.include?(pattern)
      end
    end

    attr_reader :score_rules, :toolbox, :min_coverage, :toolbox_margin

    def self.load
      settings = Setting.current
      return new(score_rules: [], toolbox: nil, min_coverage: 1r, toolbox_margin: 0r) unless settings

      strategies = Strategy.active.includes(:signals).order(:id).to_a
      score_rules = strategies.select { _1.kind == "score" }.map do |strategy|
        ScoreRule.new(strategy:, min_points: strategy.min_points, ratio_threshold: strategy.ratio_threshold.to_r,
                      tie_break_position: strategy.tie_break_position,
                      matchers: strategy.signals.sort_by(&:id).map { Matcher.build(_1) }.freeze)
      end
      new(score_rules:, toolbox: strategies.find { _1.kind == "toolbox" },
          min_coverage: settings.min_coverage.to_r, toolbox_margin: settings.toolbox_margin.to_r)
    end

    def initialize(score_rules:, toolbox:, min_coverage:, toolbox_margin:)
      @score_rules = score_rules.freeze
      @toolbox = toolbox
      @min_coverage = min_coverage
      @toolbox_margin = toolbox_margin
      @points = {}
    end

    # Points one copy of the card gives each score strategy: { strategy_id => Integer }.
    def points_for(fact)
      @points[fact.id] ||= score_rules.to_h do |rule|
        [ rule.strategy.id, rule.matchers.sum { _1.match?(fact) ? _1.weight : 0 } ]
      end
    end
  end
end
