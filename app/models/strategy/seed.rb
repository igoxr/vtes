class Strategy
  # Installs the approved configuration (Q16/Q17) without duplicating or
  # overwriting it: a strategy whose key exists is skipped with all its
  # children, the settings row is created only when absent, and nothing is
  # ever updated (STRAT-15).
  module Seed
    SCORE = { min_points: 10, ratio_threshold: BigDecimal("0.20") }.freeze
    # Capacity-increasing Master: Discipline cards Cybele can receive (STRAT-19).
    CYBELE_MASTERS = [ 100114, 100312, 100342, 100521, 100572, 100774, 101267, 101312, 101424, 101498, 101534, 102116, 102277 ].freeze
    # The six approved Combo signatures (Q17, STRAT-16..21), in position order.
    SIGNATURES = [
      { name: "Chameleon", groups: [ { 100320 => 1 } ], crypt: [ [ "title", "baron" ] ] },
      { name: "Baltimore Purge", groups: [ { 100128 => 1 } ], crypt: [ [ "any", nil ] ] },
      { name: "Nergal Beast", groups: [ { 100280 => 1 } ], crypt: [ [ "card", "201048" ], [ "card", "201049" ] ] },
      { name: "Cybelotron", groups: [ { 100280 => 1 }, { 101143 => 1 }, { 101832 => 1 }, { 102044 => 1 }, CYBELE_MASTERS.index_with(1) ],
        crypt: [ [ "card", "200305" ] ] },
      { name: "Madness Reversal", groups: [ { 101139 => 1 }, { 101629 => 1 } ],
        crypt: [ [ "clan", "Malkavian" ], [ "clan", "Malkavian antitribu" ] ] },
      { name: "Spirit Marionette + Heidelberg Castle", groups: [ { 101848 => 1 }, { 100908 => 1 } ],
        crypt: [ [ "discipline", "dom" ], [ "discipline", "obe" ] ] }
    ].freeze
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
      { key: "combo", name: "Combo", kind: "combo", signatures: SIGNATURES }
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
