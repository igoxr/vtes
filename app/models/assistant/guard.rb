module Assistant
  # What may be shown of what the model said. Every rule here is checked against
  # what was actually retrieved, not against what the model claims.
  class Guard
    STRICT = %w[rules_question ruling_question card_search unknown].freeze
    RULES = %w[rules_question ruling_question].freeze

    def initialize(reply, intent:, evidence:, banlist: nil)
      @banlist = banlist
      @reply = reply
      @intent = intent
      @evidence = evidence.index_by(&:id)
    end

    def call
      parts = @reply.parts.filter_map { judge(_1) }
      cited = parts.flat_map { _1["sources"] }.uniq
      conflicts = conflicting
      used = (cited + conflicts.flatten).uniq

      { "parts" => parts, "conflicts" => conflicts, "quotes" => parts.empty? ? [] : quotes,
        "citations" => used.map { citation(@evidence.fetch(_1)) }, "cards" => parts.empty? ? [] : suggestions, "refusal" => parts.empty? }
    end

    private
      def judge(part)
        sources = part["sources"].uniq.filter_map { @evidence[_1] }
        official = sources.any?(&:official?)
        datum = sources.any?(&:deck?)
        attached = sources.any?(&:attachment?)

        # A rule without an official source is never shown, whatever it is called;
        # the deck's own data is exempt (AST-15), unless the part also leans on
        # the user's file, which proves no rule (ATT-18).
        return if part["rule"] && !official && (!datum || attached)
        return if STRICT.include?(@intent) && sources.empty?
        return if RULES.include?(@intent) && !official
        return if part["kind"] == "fato" && sources.empty?

        kind = part["kind"]
        kind = "opiniao" if kind == "fato" && !official && !datum
        # Nothing said from the user's file can be checked by code, so it is never
        # a fact, nor passed off as an opinion of ours (ATT-20).
        kind = "inferencia" if attached
        { "kind" => kind, "text" => part["text"], "sources" => sources.map(&:id) }
      end

      # The file's words stay with the file: deleting it leaves no copy (ATT-33).
      def citation(evidence)
        return { "id" => evidence.id, "level" => evidence.level } if evidence.attachment?

        evidence.to_h.stringify_keys
      end

      # The higher authority first: it is the one that prevails (AST-19).
      def conflicting
        @reply.conflicts.filter_map do |pair|
          found = pair.grep(String).uniq.filter_map { @evidence[_1] }.reject { _1.deck? || _1.attachment? }
          found.sort_by(&:level).map(&:id) if found.size == 2
        end.uniq
      end

      # Only cards the catalog resolves to one active card; a banned one is marked (AST-28..30).
      def suggestions
        banned = @banlist&.active_years || {}
        @reply.cards.filter_map { CardNames.find(_1) }.uniq(&:id).map do |card|
          { "card" => Catalog::CardReference.label(card), "card_id" => card.id, "banned" => banned.key?(card.id) }
        end
      end

      # A quoted card text is always the catalog's (AST-20).
      def quotes
        @reply.quotes.filter_map do |quote|
          card = Assistant::CardNames.find(quote["card"])
          next unless card

          said = quote["text"].to_s.squish
          { "card" => card.name, "card_id" => card.id, "text" => card.text.to_s,
            "replaced" => said != card.text.to_s.squish }
        end
      end
  end
end
