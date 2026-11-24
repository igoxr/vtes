class Deck
  # What a deck requires against what one user owns (DECK-21, DECK-22). Owned
  # copies of a card are summed over every printing, condition and language of
  # that user's collection only; the breakdown keeps one entry per printing.
  # Read-only, with a bounded number of queries whatever the deck size.
  class CollectionComparison
    SECTIONS = %w[crypt library].freeze

    Row = Data.define(:card, :section, :required, :owned, :missing, :printings)
    PrintingCount = Data.define(:printing, :quantity)
    Totals = Data.define(:required, :owned, :missing)

    def initialize(deck, user)
      @deck = deck
      @user = user
    end

    # One row per deck line, crypt first, then by card name.
    def rows
      @rows ||= begin
        lines = @deck.deck_cards.includes(:card).to_a
        owned = owned_by_card(lines.map(&:card_id))

        lines.map do |line|
          printings = owned.fetch(line.card_id, [])
          quantity = printings.sum(&:quantity)
          Row.new(card: line.card, section: line.section, required: line.quantity, owned: quantity,
            missing: [ line.quantity - quantity, 0 ].max, printings:)
        end.sort_by { [ SECTIONS.index(_1.section), _1.card.name, _1.card.id ] }
      end
    end

    # { "crypt" => Totals, "library" => Totals }; owned is capped at required
    # per card, so a surplus of one card never hides another card's shortage.
    def totals
      SECTIONS.index_with do |section|
        section_rows = rows.select { _1.section == section }
        Totals.new(required: section_rows.sum(&:required), owned: section_rows.sum { [ _1.owned, _1.required ].min },
          missing: section_rows.sum(&:missing))
      end
    end

    private

    # { card_id => [PrintingCount] } ordered by set release date, from one
    # aggregate query (plus the preload of the sets).
    def owned_by_card(card_ids)
      return {} if card_ids.empty?

      Printing.joins(:card_set, :collection_items)
        .where(card_id: card_ids, collection_items: { user_id: @user.id })
        .group("printings.id", "card_sets.release_date")
        .order(Arel.sql("card_sets.release_date NULLS LAST, printings.id"))
        .select("printings.*, SUM(collection_items.quantity) AS owned_quantity")
        .preload(:card_set)
        .map { PrintingCount.new(printing: _1, quantity: _1.owned_quantity.to_i) }
        .group_by { _1.printing.card_id }
    end
  end
end
