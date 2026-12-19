class Strategy
  # The single classification rule (STRAT-01..03, STRAT-15). Pure: reads only the
  # config and the evidence. Returns the strategy, or nil for "Sem estratégia definida".
  class Classifier
    def initialize(config)
      @config = config
    end

    def call(evidence)
      signature = @config.signatures.find { match?(_1, evidence) }
      return signature.strategy if signature

      total = evidence.library_total
      return if total.zero? || evidence.resolved_library_total < @config.min_coverage * total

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

    # Every group has a card with enough copies and, when there are crypt
    # requirements, some resolved crypt card meets one of them.
    def match?(signature, evidence)
      signature.groups.any? && signature.groups.all? { |cards| cards.any? { |card_id, min| evidence.count_of(card_id) >= min } } &&
        (signature.crypt.empty? || evidence.crypt_facts.any? { |fact| signature.crypt.any? { crypt_match?(fact, *_1) } })
    end

    def crypt_match?(fact, kind, value)
      case kind
      when "any" then true
      when "card" then fact.id == value.to_i
      when "clan" then fact.clans.any? { _1.casecmp?(value) }
      when "title" then fact.titles.any? { _1.casecmp?(value) }
      when "discipline" then fact.disciplines.any? { _1.casecmp?(value) }
      end
    end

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
