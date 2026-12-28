module Knowledge
  # The passages that come from the database: card texts, rulings and TWDA decks
  # (KNW-02, KNW-28, KNW-14). Public data only; no table of a user is read (KNW-10).
  class Corpus
    KINDS = %w[card ruling twda_deck].freeze

    def initialize(settings: Knowledge::Settings.current)
      @limit = settings.chunk_max_chars
    end

    def self.scope(kind) = Chunk.where(kind:)

    def items(kind)
      { "card" => -> { cards }, "ruling" => -> { rulings }, "twda_deck" => -> { decks } }.fetch(kind).call
    end

    private
      def cards
        versions = CardVersion.where(current: true).pluck(:card_id, :source_id, :collected_at)
                              .to_h { |card_id, *rest| [ card_id, rest ] }
        fallback = Source.fetch("vekn_cards").id

        Card.active.where.not(text: [ nil, "" ]).order(:id).map do |card|
          source_id, collected_at = versions.fetch(card.id, [ fallback, card.updated_at ])
          Item.new(kind: "card", reference: "card:#{card.id}", source_id:, title: card.name, collected_at:,
                   content: card.text, metadata: { "card_id" => card.id })
        end
      end

      def rulings
        seen = Hash.new(0)
        CardRuling.where(current: true).joins(:card).merge(Card.active).includes(:card).order(:card_id, :id).map do |ruling|
          reference = "ruling:#{ruling.card_id}:#{ruling.external_id.presence || ruling.id}"
          reference = "#{reference}-#{seen[reference]}" if (seen[reference] += 1) > 1
          Item.new(kind: "ruling", reference:, source_id: ruling.source_id, title: "Ruling: #{ruling.card.name}",
                   collected_at: ruling.collected_at, language: ruling.language, content: ruling.text,
                   metadata: { "card_id" => ruling.card_id })
        end
      end

      def decks
        fallback = Source.fetch("krcg_twda").id

        Twda::Deck.with_effective_strategy.preload(deck_cards: :card).order(:id).map do |deck|
          Item.new(kind: "twda_deck", reference: "twda:#{deck.external_id}", source_id: deck.source_id || fallback,
                   title: deck.display_name, collected_at: deck.collected_at || deck.updated_at,
                   content: deck_text(deck, strategies[deck.effective_strategy_id]),
                   metadata: { "external_id" => deck.external_id })
        end
      end

      def strategies
        @strategies ||= Strategy.pluck(:id, :name).to_h
      end

      # Only the comment is cut to fit the limit (KNW-14).
      def deck_text(deck, strategy)
        lines = [ "Deck: #{deck.display_name}", "Archetype: #{[ deck.archetype_clan, deck.archetype_label ].compact_blank.uniq.join(", ")}" ]
        lines << "Strategy: #{strategy}" if strategy
        lines << "Cards: #{deck.deck_cards.map { "#{_1.count}x #{_1.card&.name || _1.printed_name}" }.join(", ")}"
        head = lines.join("\n")
        room = @limit - head.size - "\nComment: ".size
        return head if deck.comment.blank? || room <= 0

        "#{head}\nComment: #{deck.comment.squish.truncate(room)}"
      end
  end
end
