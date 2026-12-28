# What the deck page renders: sorted lines, legality, statistics and the crypt and library as
# list entries with their summaries (LAY-58, LAY-65, LAY-66); @owner tells the view whether to
# show the owner-only controls. `type` narrows the library (LAY-66) and `view` picks the mode (LAY-131), by the address only.
module DeckPage
  extend ActiveSupport::Concern
  include DeckListView

  included { helper_method :list_params }

  private
    # The mode and type of the address that a change of a line returns to; the default mode adds nothing (LAY-134).
    def list_params
      { view: (list_view unless list_view == DeckListView::VIEWS.first), type: params[:type].to_s.presence }.compact
    end

    def load_deck_page(deck, type: nil)
      @deck = deck
      @owner = deck.user_id == Current.user&.id
      @lines = deck.lines.sort_by { [ _1.card.name.downcase, _1.card.crypt_group.to_s, _1.card.advanced? ? 1 : 0 ] }
      @legality = Deck::Legality.new(@lines, ruleset: deck.ruleset)
      @statistics = Deck::Statistics.new(@lines)
      @type = type.presence
      @view = list_view
      @summary = Deck::ListSummary.new(@lines.map { list_entry(_1) })
      @shown = @summary.filter(type: @type)
      @deck_cards = @lines.index_by(&:card_id)
    end

    def list_entry(line)
      card = line.card
      Deck::ListEntry.new(kind: card.kind, quantity: line.quantity, card:, name: card.name, types: card.card_type.split("/"), comment: nil)
    end
end
