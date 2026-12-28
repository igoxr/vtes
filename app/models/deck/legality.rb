class Deck
  # What the screens read of a deck's validation (DECK-07..10). `lines` is any
  # enumerable of objects responding to `card` and `quantity` (deck lines or
  # import preview lines). An illegal deck is still a valid draft; this only
  # reports which rules it breaks.
  class Legality
    ANY_GROUP = Validation::ANY_GROUP

    def self.groups_legal?(groups, span: Format.default&.current_ruleset&.crypt_group_span)
      Validation.groups_legal?(groups, span:)
    end

    attr_reader :ruleset, :banlist

    def initialize(lines, ruleset: Format.default&.current_ruleset, banlist: Banlist.current)
      @ruleset = ruleset
      @banlist = banlist
      @validation = Validation.new(lines, ruleset:, banlist:)
    end

    delegate :crypt_groups, :crypt_total, :library_total, :validated?, to: :@validation
    delegate :crypt_min, :library_range, to: :ruleset, allow_nil: true

    # Broken rules, in display order.
    def violations = @validation.errors.map(&:key).uniq

    # pt-BR text of each error, with the counts that break the rule.
    def messages(except: nil) = @validation.errors.reject { _1.key == except }.map(&:message)

    def legal? = violations.empty?
  end
end
