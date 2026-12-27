module Catalog
  # Canonical text label of a card and resolution of text references back to
  # cards (AD-011). A crypt label carries the group and the advanced flag the
  # way KRCG's `full_name` does, so every exported line names exactly one card.
  # Resolution never picks one of several matches: the caller gets them all.
  class CardReference
    Reference = Data.define(:kind, :name, :group, :advanced)

    ANY_GROUP = "ANY"
    # The catalog files "The Coven" as "Coven, The"; either form of an article names that card.
    LEADING_ARTICLE = /\A(the|an|a)\s+(.+)\z/i
    TRAILING_ARTICLE = /\A(.+?),\s*(the|an|a)\z/i
    QUALIFIER = /\s*\((?:G(\d+|ANY))?\s*(ADV)?\)\z/i

    # `(G2)` → group "2", not advanced; `(G2 ADV)` → group "2", advanced;
    # `(ADV)` → advanced, any group; no qualifier → both unstated (nil).
    # Parentheses that are part of the name (`Lodin (Olaf Holte)`) stay.
    def self.parse(kind, text)
      text = text.to_s.strip
      match = QUALIFIER.match(text)
      return Reference.new(kind: kind.to_s, name: text, group: nil, advanced: nil) unless match && (match[1] || match[2])

      group = match[1] && (match[1].casecmp?(ANY_GROUP) ? ANY_GROUP : match[1].to_i.to_s)
      Reference.new(kind: kind.to_s, name: match.pre_match.strip, group:, advanced: match[2] ? true : (group ? false : nil))
    end

    # Library: the name. Crypt: `Name (G3)` / `Name (G3 ADV)`; group ANY: `Name` / `Name (ADV)`.
    def self.label(card)
      return card.name unless card.crypt?

      group = card.crypt_group.presence
      if group.nil? || group == ANY_GROUP
        card.advanced? ? "#{card.name} (ADV)" : card.name
      else
        "#{card.name} (G#{group}#{' ADV' if card.advanced?})"
      end
    end

    # Returns { Reference => Card | :not_found | Array<Card> } with one query,
    # whatever the number of references. Names match ignoring case and accents,
    # within the reference's kind; a stated group or advanced flag then filters.
    # The name as written wins; only when it finds nothing is the other form of
    # a leading/trailing article tried ("The Coven" <-> "Coven, The").
    # An active card wins over a retired homonym; a retired one alone resolves (SRC-18).
    def self.resolve(references)
      references = references.uniq
      alternates = references.to_h { |reference| [ reference, article_alternate(reference.name) ] }.compact
      matches = candidates(references + alternates.map { |reference, name| reference.with(name:) })

      references.to_h do |reference|
        found = matches.fetch([ reference.kind, reference.name ], []).select { |card| qualified?(card, reference) }
        if found.empty? && alternates.key?(reference)
          found = matches.fetch([ reference.kind, alternates[reference] ], []).select { |card| qualified?(card, reference) }
        end
        found = found.reject(&:retired_at).presence || found
        outcome = found.size == 1 ? found.first : (found.empty? ? :not_found : found.sort_by(&:id))
        [ reference, outcome ]
      end
    end

    # Cards keyed by the [kind, name] they were matched from. The input name
    # travels through SQL unchanged, so the normalization is PostgreSQL's alone.
    def self.candidates(references)
      return {} if references.empty?

      pairs = references.map { |reference| [ reference.kind, reference.name ] }.uniq
      join = Card.sanitize_sql_array([
        "JOIN unnest(ARRAY[?]::text[], ARRAY[?]::text[]) AS refs(kind, name) " \
        "ON cards.kind = refs.kind AND lower(cards.name_search) = lower(unaccent(refs.name))",
        pairs.map(&:first), pairs.map(&:last)
      ])
      Card.joins(join).select("cards.*, refs.kind AS ref_kind, refs.name AS ref_name").to_a
          .group_by { |card| [ card.ref_kind, card.ref_name ] }
    end
    private_class_method :candidates

    def self.article_alternate(name)
      if (match = LEADING_ARTICLE.match(name))
        "#{match[2]}, #{match[1]}"
      elsif (match = TRAILING_ARTICLE.match(name))
        "#{match[2]} #{match[1]}"
      end
    end
    private_class_method :article_alternate

    def self.qualified?(card, reference)
      (reference.group.nil? || card.crypt_group.to_s.upcase == reference.group) &&
        (reference.advanced.nil? || card.advanced? == reference.advanced)
    end
    private_class_method :qualified?
  end
end
