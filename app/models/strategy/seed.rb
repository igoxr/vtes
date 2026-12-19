class Strategy
  # Installs the approved configuration (Q16/Q17) without duplicating or
  # overwriting it: a strategy whose key exists is skipped with all its
  # children, the settings row is created only when absent, and nothing is
  # ever updated (STRAT-15).
  module Seed
    SCORE = { min_points: 10, ratio_threshold: BigDecimal("0.20") }.freeze
    STRATEGIES = [
      { key: "bleed", name: "Bleed", kind: "score", tie_break_position: 2, **SCORE,
        signals: [ { source: "text", pattern: "bleed", weight: 1 } ] },
      { key: "vote", name: "Vote", kind: "score", tie_break_position: 1, **SCORE,
        signals: [ { source: "type", pattern: "political action", weight: 1 }, { source: "text", pattern: "referendum", weight: 1 } ] },
      { key: "wall", name: "Wall", kind: "score", tie_break_position: 3, **SCORE,
        signals: [ { source: "text", pattern: "intercept", weight: 1 }, { source: "type", pattern: "reaction", weight: 1 } ] },
      { key: "rush", name: "Rush", kind: "score", tie_break_position: 4, **SCORE,
        signals: [ { source: "type", pattern: "combat", weight: 1 }, { source: "text", pattern: "enter combat|rush", weight: 1 } ] },
      { key: "toolbox", name: "Toolbox", kind: "toolbox" },
      { key: "combo", name: "Combo", kind: "combo", signatures: [] }
    ].freeze
    SETTINGS = { min_coverage: BigDecimal("0.90"), toolbox_margin: BigDecimal("0.25") }.freeze

    def self.call
      Strategy.transaction do
        STRATEGIES.each do |attributes|
          next if Strategy.exists?(key: attributes[:key])

          strategy = Strategy.create!(attributes.except(:signals, :signatures))
          attributes.fetch(:signals, []).each { strategy.signals.create!(_1) }
          attributes.fetch(:signatures, []).each_with_index { |signature, index| create_signature(strategy, signature, index + 1) }
        end
        Setting.create!(id: 1, **SETTINGS) unless Setting.exists?(id: 1)
      end
    end

    # `groups` lists alternative card groups as { card_id => min_quantity };
    # `crypt` lists [kind, value] requirements.
    def self.create_signature(strategy, signature, position)
      record = strategy.combo_signatures.create!(name: signature[:name], position:)
      signature[:groups].each.with_index(1) do |cards, group|
        cards.each { |card_id, min_quantity| record.signature_cards.create!(card_id:, min_quantity:, alternative_group: group) }
      end
      signature[:crypt].each { |kind, value| record.crypt_requirements.create!(kind:, value:) }
    end
    private_class_method :create_signature
  end
end
