class Deck
  # The one legality rule (FMT-01, FMT-02, FMT-08, FMT-10): every limit comes
  # from the ruleset. `lines` respond to `card` and `quantity`.
  class Validation
    ANY_GROUP = "ANY"

    Issue = Data.define(:key, :params) do
      def message = I18n.t("decks.legality.#{key}", **params)
    end

    # The crypt group rule over concrete integer groups, in any order and with
    # repeats: at most `span` consecutive ones; a nil span means no limit.
    def self.groups_legal?(groups, span:)
      distinct = groups.uniq.sort
      span.nil? || distinct.size <= 1 || distinct.last - distinct.first < span
    end

    attr_reader :lines, :ruleset

    def initialize(lines, ruleset:)
      @lines = lines.to_a
      @ruleset = ruleset
    end

    def errors
      @errors ||= [].tap do |errors|
        errors << issue(:crypt_too_small, count: crypt_total, minimum: ruleset.crypt_min) if crypt_total < ruleset.crypt_min
        errors << issue(:library_too_small, count: library_total, minimum: ruleset.library_min) if library_total < ruleset.library_min
        errors << issue(:library_too_large, count: library_total, maximum: ruleset.library_max) if library_total > ruleset.library_max
        errors << groups_issue unless self.class.groups_legal?(crypt_groups, span: ruleset.crypt_group_span)
      end
    end

    # Concrete crypt groups, sorted. `ANY` is neutral (DKB-05) and left out.
    def crypt_groups
      @crypt_groups ||= crypt_lines.map { _1.card.crypt_group }
        .reject { _1.blank? || _1 == ANY_GROUP }.map(&:to_i).uniq.sort
    end

    def crypt_total = crypt_lines.sum(&:quantity)

    def library_total = lines.reject { _1.card.crypt? }.sum(&:quantity)

    private
      def crypt_lines = lines.select { _1.card.crypt? }

      def issue(key, **params) = Issue.new(key:, params:)

      def groups_issue
        span = ruleset.crypt_group_span
        issue(:crypt_groups_invalid, groups: crypt_groups.join(", "), span: I18n.t("decks.legality.span.#{span}", default: span.to_s))
      end
  end
end
