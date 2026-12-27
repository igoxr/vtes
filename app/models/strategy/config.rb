class Strategy
  # An immutable snapshot of the active configuration, read once per
  # classification operation (STRAT-01). Without the settings row (a database
  # the seed has not reached yet) nothing qualifies and every deck classifies
  # as "Sem estratégia definida".
  class Config
    REGEX_TIMEOUT = 0.1

    ScoreRule = Data.define(:strategy, :min_points, :ratio_threshold, :tie_break_position, :matchers)

    # `groups`: one { card_id => min_quantity } per alternative group;
    # `crypt`: [kind, value] requirements, any one of which a crypt card must meet.
    Signature = Data.define(:strategy, :groups, :crypt) do
      def self.build(record)
        groups = record.signature_cards.sort_by(&:id).group_by(&:alternative_group).sort.map do |_, cards|
          cards.to_h { [ _1.card_id, _1.min_quantity ] }.freeze
        end
        new(strategy: record.strategy, groups: groups.freeze,
            crypt: record.crypt_requirements.sort_by(&:id).map { [ _1.kind, _1.value ] }.freeze)
      end
    end

    # A signal compiled once: a case-insensitive regex over the card text, or a
    # case-insensitive substring of the card type.
    # `name`, "<strategy>: <pattern>", identifies the signal when it times out.
    Matcher = Data.define(:name, :source, :pattern, :weight) do
      def self.build(signal)
        pattern = if signal.source == "text"
          Regexp.new(signal.pattern, Regexp::IGNORECASE, timeout: REGEX_TIMEOUT)
        else
          signal.pattern.downcase
        end
        new(name: "#{signal.strategy.name}: #{signal.pattern}", source: signal.source, pattern:, weight: signal.weight)
      end

      def match?(fact)
        source == "text" ? pattern.match?(fact.text) : fact.card_type.downcase.include?(pattern)
      rescue Regexp::TimeoutError
        raise SignalTimeout.new(self)
      end
    end

    attr_reader :signatures, :score_rules, :toolbox, :min_coverage, :toolbox_margin

    def self.load
      settings = Setting.current
      return new(signatures: [], score_rules: [], toolbox: nil, min_coverage: 1r, toolbox_margin: 0r) unless settings

      strategies = Strategy.active.includes(:signals).order(:id).to_a
      score_rules = strategies.select { _1.kind == "score" }.map do |strategy|
        ScoreRule.new(strategy:, min_points: strategy.min_points, ratio_threshold: strategy.ratio_threshold.to_r,
                      tie_break_position: strategy.tie_break_position,
                      matchers: strategy.signals.sort_by(&:id).map { Matcher.build(_1) }.freeze)
      end
      new(signatures: load_signatures, score_rules:, toolbox: strategies.find { _1.kind == "toolbox" },
          min_coverage: settings.min_coverage.to_r, toolbox_margin: settings.toolbox_margin.to_r)
    end

    # Active signatures of every active combo strategy, in [position, id] order.
    def self.load_signatures
      ComboSignature.where(active: true).joins(:strategy).merge(Strategy.active.where(kind: "combo"))
                    .includes(:strategy, :signature_cards, :crypt_requirements).order(:position, :id)
                    .map { Signature.build(_1) }
    end
    private_class_method :load_signatures

    def initialize(signatures:, score_rules:, toolbox:, min_coverage:, toolbox_margin:)
      @signatures = signatures.freeze
      @score_rules = score_rules.freeze
      @toolbox = toolbox
      @min_coverage = min_coverage
      @toolbox_margin = toolbox_margin
      @points = {}
    end

    # The same snapshot without one signal, with no points computed yet.
    def without(matcher)
      rules = score_rules.map { _1.with(matchers: (_1.matchers - [ matcher ]).freeze) }
      self.class.new(signatures:, score_rules: rules, toolbox:, min_coverage:, toolbox_margin:)
    end

    # Points one copy of the card gives each score strategy: { strategy_id => Integer }.
    def points_for(fact)
      @points[fact.id] ||= score_rules.to_h do |rule|
        [ rule.strategy.id, rule.matchers.sum { _1.match?(fact) ? _1.weight : 0 } ]
      end
    end
  end
end
