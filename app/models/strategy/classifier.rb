class Strategy
  # The single classification rule (STRAT-01..03). Pure: reads only the config
  # and the evidence. Returns the strategy, or nil for "Sem estratégia definida".
  class Classifier
    def initialize(config)
      @config = config
    end

    def call(evidence)
      total = evidence.library_total
      points = points(evidence)
      qualified = @config.score_rules.filter_map do |rule|
        score = points[rule.strategy.id]
        [ rule, score ] if score >= rule.min_points && score >= rule.ratio_threshold * total
      end
      return if qualified.empty?

      (leader, top), second = qualified.sort_by { |rule, score| [ -score, rule.tie_break_position ] }
      toolbox?(top, second&.last) ? @config.toolbox : leader.strategy
    end

    private

    # Integer points per score strategy, over resolved library copies only.
    def points(evidence)
      evidence.resolved_library.each_with_object(Hash.new(0)) do |(fact, count), totals|
        @config.points_for(fact).each { |strategy_id, weight| totals[strategy_id] += weight * count }
      end
    end

    # Only a qualified runner-up counts (P2); an exact tie follows the configured order.
    def toolbox?(top, second)
      return false unless @config.toolbox && second && top != second

      top <= second * (1 + @config.toolbox_margin)
    end
  end
end
