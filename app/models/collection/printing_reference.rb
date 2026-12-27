module Collection
  # Resolves the printing a CSV row points at (COL-07, COL-09). With a card id
  # the printing is (card_id, set_abbrev) and the name is informative only;
  # without it, it is the exact (set_abbrev, card_name). Never picks one of
  # several: a name shared by two printings of a set is :ambiguous. By name, an
  # active printing wins over a retired homonym (SRC-18).
  class PrintingReference
    Reference = Data.define(:set_abbrev, :card_id, :card_name)

    # Returns { Reference => Printing | :not_found | :ambiguous } with at most
    # two queries, whatever the number of references.
    def self.resolve(references)
      references = references.uniq
      by_id, by_name = references.partition(&:card_id)
      found_by_id = find_by_id(by_id)
      found_by_name = find_by_name(by_name)

      references.to_h do |reference|
        outcome =
          if reference.card_id
            found_by_id.fetch([ reference.card_id, reference.set_abbrev ], []).first || :not_found
          else
            matches = found_by_name.fetch([ reference.set_abbrev, reference.card_name ], [])
            matches = matches.reject(&:retired_at).presence || matches
            matches.size > 1 ? :ambiguous : (matches.first || :not_found)
          end
        [ reference, outcome ]
      end
    end

    def self.find_by_id(references)
      return {} if references.empty?

      scope = Printing.where(card_id: references.map(&:card_id).uniq)
      candidates(scope, references.map(&:set_abbrev).uniq).group_by { |printing| [ printing.card_id, printing.set_abbrev ] }
    end
    private_class_method :find_by_id

    def self.find_by_name(references)
      return {} if references.empty?

      scope = Printing.where(cards: { name: references.map(&:card_name).uniq })
      candidates(scope, references.map(&:set_abbrev).uniq).group_by { |printing| [ printing.set_abbrev, printing.card_name ] }
    end
    private_class_method :find_by_name

    def self.candidates(scope, abbrevs)
      scope.joins(:card, :card_set)
           .where(card_sets: { abbrev: abbrevs })
           .select("printings.*, card_sets.abbrev AS set_abbrev, cards.name AS card_name")
           .to_a
    end
    private_class_method :candidates
  end
end
