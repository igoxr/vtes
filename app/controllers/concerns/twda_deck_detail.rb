# What the TWDA deck detail reads, for the page itself and for the strategy form that renders it
# again with an error (STRAT-10): the deck, its lines as Deck::ListSummary takes them and the
# search, type and mode of the address (LAY-25, LAY-35, LAY-43).
module TwdaDeckDetail
  extend ActiveSupport::Concern

  VIEWS = %w[tactical banner].freeze
  INCLUDES = [ :archetype_disciplines, :auto_strategy,
               { strategy_correction: :strategy, event: :country, deck_cards: { card: Deck::ListSummary::CARD_INCLUDES } } ].freeze

  private
    def load_detail(scope)
      @deck = Twda::Deck.includes(INCLUDES).find_by!(scope)
      @summary = Deck::ListSummary.new(@deck.deck_cards.map { list_entry(_1) })
      @q = params[:q].to_s.strip
      @type = params[:type].to_s.presence
      @view = params[:view].presence_in(VIEWS) || VIEWS.first
      @lines = @summary.filter(q: @q, type: @type)
    end

    # The source's types; a line the source left without them takes the catalog's.
    def list_entry(line)
      types = line.card_types.to_s.split("/").map(&:strip).compact_blank
      types = line.card.card_type.split("/") if types.empty? && line.card

      Deck::ListEntry.new(kind: line.kind, quantity: line.count, card: line.card, types:, comment: line.comment,
                          name: [ line.printed_name, line.suffix.presence, line.unicity_suffix.presence ].compact.join(" "))
    end
end
