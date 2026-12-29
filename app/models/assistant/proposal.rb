module Assistant
  # A change to the linked deck suggested by the model, judged by the system
  # before anything can be applied (AST-61..63). An applicable one carries the
  # lines with before and after and what the deck was when it was made.
  class Proposal
    OPS = %w[add remove set].freeze
    Line = Data.define(:card, :quantity)

    def initialize(deck, changes, settings: Settings.current)
      @deck = deck
      @changes = changes
      @settings = settings
    end

    # nil when the model proposed nothing.
    def call
      return if @changes.nil? || @changes == []

      lines = resolve
      return text_only(lines) if lines.is_a?(Symbol)

      broken = self.class.new_errors(@deck, self.class.quantities(@deck, lines))
      return text_only(:invalid_deck, broken.map(&:message)) if broken.any?

      { "applicable" => true, "lines" => lines, "fingerprint" => DeckContext.fingerprint(@deck) }
    end

    def self.quantities(deck, lines)
      current = DeckCard.where(deck_id: deck.id).pluck(:card_id, :quantity).to_h
      lines.each { current[_1["card_id"]] = _1["after"] }
      current.reject { _2.zero? }
    end

    # Errors the deck would have after and does not have now. Size and group
    # errors are the same error whatever the count; card errors are per card.
    def self.new_errors(deck, quantities)
      cards = Card.where(id: quantities.keys).index_by(&:id)
      after = quantities.map { |card_id, quantity| Line.new(card: cards.fetch(card_id), quantity:) }
      judge = ->(lines) { Deck::Validation.new(lines, ruleset: deck.ruleset, banlist: Banlist.current).errors }
      identity = ->(issue) { [ issue.key, issue.params[:name] ] }
      existing = judge.(deck.lines.reload.to_a).map(&identity)

      judge.(after).reject { existing.include?(identity.(_1)) }
    end

    private
      # What the model wrote, as text, so the user still reads the idea.
      def text_only(reason, details = [])
        written = Array(@changes).first(@settings.max_changes).filter_map do |change|
          "#{change["op"]} #{change["quantity"]} #{change["card"]}".squish.truncate(120) if change.is_a?(Hash)
        end
        { "applicable" => false, "reason" => reason.to_s, "details" => details, "written" => written }
      end

      def resolve
        return :malformed unless @changes.is_a?(Array) && @changes.all? { well_formed?(_1) }
        return :too_many if @changes.size > @settings.max_changes

        current = DeckCard.where(deck_id: @deck.id).pluck(:card_id, :quantity).to_h
        seen = {}
        @changes.map do |change|
          card = CardNames.find(change["card"]) or return :unknown_card
          return :repeated if seen[card.id]

          seen[card.id] = true
          before = current.fetch(card.id, 0)
          after = result(change, before)
          return after if after.is_a?(Symbol)

          { "card_id" => card.id, "card" => Catalog::CardReference.label(card), "before" => before, "after" => after }
        end
      end

      def well_formed?(change)
        change.is_a?(Hash) && OPS.include?(change["op"]) && change["card"].is_a?(String) && change["quantity"].is_a?(Integer)
      end

      def result(change, before)
        quantity = change["quantity"]
        return :quantity unless DeckCard::QUANTITY_RANGE.cover?(quantity)
        return :absent if change["op"] != "add" && before.zero?

        after = case change["op"]
        when "add" then before + quantity
        when "remove" then before - quantity
        else quantity
        end
        after.between?(0, DeckCard::QUANTITY_RANGE.max) ? after : :quantity
      end
  end
end
