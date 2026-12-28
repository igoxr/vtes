class Deck
  # The one legality rule: every limit comes from the ruleset and every ban from
  # the banlist. `lines` respond to `card` and `quantity`; a line whose card is
  # not in the catalog has a nil card and responds to `name`.
  class Validation
    ANY_GROUP = "ANY"

    Issue = Data.define(:key, :params) do
      def message = I18n.t("decks.legality.#{key}", **params)
    end

    # FMT-03.
    Result = Data.define(:valid, :errors, :warnings, :ruleset_version, :banlist_version, :validated_at)

    # The crypt group rule over concrete integer groups, in any order and with
    # repeats: at most `span` consecutive ones; a nil span means no limit.
    def self.groups_legal?(groups, span:)
      distinct = groups.uniq.sort
      span.nil? || distinct.size <= 1 || distinct.last - distinct.first < span
    end

    attr_reader :lines, :ruleset, :banlist

    def initialize(lines, ruleset:, banlist:)
      @lines = lines.to_a
      @ruleset = ruleset
      @banlist = banlist
    end

    # Without a ruleset or a banlist nothing can be called legal (FMT-13).
    def validated? = !ruleset.nil? && !banlist.nil?

    def call(warnings: [])
      Result.new(valid: errors.empty?, errors:, warnings:, ruleset_version: ruleset&.version,
                 banlist_version: banlist&.version, validated_at: Time.current)
    end

    def errors
      @errors ||= validated? ? size_errors + group_errors + card_errors : [ issue(:not_validated) ]
    end

    # Concrete crypt groups, sorted. `ANY` is neutral (DKB-05) and left out.
    def crypt_groups
      @crypt_groups ||= crypt_lines.map { _1.card.crypt_group }
        .reject { _1.blank? || _1 == ANY_GROUP }.map(&:to_i).uniq.sort
    end

    def crypt_total = crypt_lines.sum(&:quantity)

    def library_total = known_lines.reject { _1.card.crypt? }.sum(&:quantity)

    private
      def known_lines = lines.reject { _1.card.nil? }

      def crypt_lines = known_lines.select { _1.card.crypt? }

      def issue(key, **params) = Issue.new(key:, params:)

      def size_errors
        [].tap do |errors|
          errors << issue(:crypt_too_small, count: crypt_total, minimum: ruleset.crypt_min) if crypt_total < ruleset.crypt_min
          errors << issue(:library_too_small, count: library_total, minimum: ruleset.library_min) if library_total < ruleset.library_min
          errors << issue(:library_too_large, count: library_total, maximum: ruleset.library_max) if library_total > ruleset.library_max
        end
      end

      def group_errors
        span = ruleset.crypt_group_span
        return [] if self.class.groups_legal?(crypt_groups, span:)

        [ issue(:crypt_groups_invalid, groups: crypt_groups.join(", "), span: I18n.t("decks.legality.span.#{span}", default: span.to_s)) ]
      end

      def card_errors
        cards = known_lines.map(&:card).uniq(&:id).sort_by(&:name)
        cards.select { banlist.active_years.key?(_1.id) }.map { issue(:banned_card, name: _1.name) } +
          cards.select(&:retired_at).map { issue(:retired_card, name: _1.name) } +
          lines.select { _1.card.nil? }.map { issue(:missing_card, name: _1.name) }
      end
  end
end
