module Twda
  # Copy of a TWDA deck into a new private deck of a user (TWDA-22/23). Only
  # resolved lines are copied; the others are listed as omitted. The TWDA deck
  # is only read. The copy is born with the snapshot of its origin (USA-13/14).
  class DeckCopy
    def initialize(twda_deck)
      @twda_deck = twda_deck
      @lines = twda_deck.deck_cards.to_a
    end

    def resolved_lines = @lines.select(&:resolved?)

    def omitted_lines = @lines.reject(&:resolved?)

    def quantities = resolved_lines.to_h { [ _1.card_id, _1.count ] }

    # Always fits the deck name rule: 1..100 characters, no line break.
    def name = @twda_deck.display_name.squish.truncate(::Deck::NAME_LENGTH.max)

    def copyable? = resolved_lines.any?

    # The new deck, or nil when no line is resolved (nothing is written then).
    def create!(user)
      return unless copyable?

      ::Deck.transaction(requires_new: true) do
        deck = user.decks.create!(name:, public: false)
        deck.replace_lines!(quantities)
        deck.create_twda_origin!(origin_attributes)
        deck
      end
    end

    private
      def origin_attributes
        { twda_deck: @twda_deck, twda_external_id: @twda_deck.external_id, twda_name: @twda_deck.display_name,
          unrecognized_cards: omitted_lines.size, unrecognized_copies: omitted_lines.sum(&:count) }
      end
  end
end
