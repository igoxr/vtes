class Deck
  # Canonical deck text (DECK-16, AD-011): `Deck Name:`, then the Crypt and the
  # Library sections with their totals and one `<quantity>x <label>` line per
  # card, ordered by label. Both sections are always printed, so the text reads
  # back through Deck::TextImport (DECK-17).
  class TextExport
    SECTIONS = { "Crypt" => true, "Library" => false }.freeze

    def initialize(deck)
      @deck = deck
    end

    def to_s
      lines = @deck.lines.to_a
      blocks = SECTIONS.map do |title, crypt|
        section(title, lines.select { _1.card.crypt? == crypt })
      end
      ([ "Deck Name: #{@deck.name}" ] + blocks).join("\n\n") + "\n"
    end

    private

    def section(title, lines)
      rows = lines.map { [ Catalog::CardReference.label(_1.card), _1 ] }
                  .sort_by { |label, line| [ label.downcase, line.card_id ] }
      header = "#{title} (#{lines.sum(&:quantity)} cards)"
      ([ header ] + rows.map { |label, line| "#{line.quantity}x #{label}" }).join("\n")
    end
  end
end
