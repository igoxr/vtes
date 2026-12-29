module Assistant
  # What the model reads about the linked deck: cards, format, validation,
  # statistics, strategy and opening-draw odds. Never the owner's account nor
  # the deck's name, which is free text of the user (AST-27).
  class DeckContext
    CRYPT_DRAW = 4
    LIBRARY_DRAW = 7

    def initialize(deck)
      @deck = deck
      @lines = deck.lines.sort_by { [ _1.card.name.downcase, _1.card.crypt_group.to_s, _1.card_id ] }
    end

    # What a proposal was made against: the format and every line.
    def self.fingerprint(deck)
      lines = DeckCard.where(deck_id: deck.id).order(:card_id).pluck(:card_id, :quantity)
      Digest::SHA256.hexdigest([ deck.format_id, lines ].to_json)
    end

    def evidence
      [ rules, numbers, section("Cripta", crypt, CRYPT_DRAW), section("Biblioteca", library, LIBRARY_DRAW) ]
        .each_with_index.map { |text, index| Evidence.deck_datum("D#{index + 1}", text) }
    end

    private
      def crypt = @lines.select { _1.card.crypt? }
      def library = @lines.reject { _1.card.crypt? }

      def rules
        ruleset = @deck.ruleset
        legality = Deck::Legality.new(@lines, ruleset:)
        problems = legality.messages.presence&.join("; ") || "nenhum"
        "Formato: #{(@deck.deck_format || Format.default)&.name} (regras #{ruleset&.version}). Problemas de validação: #{problems}"
      end

      def numbers
        statistics = Deck::Statistics.new(@lines)
        counts = ->(hash) { hash.map { "#{_1} #{_2}" }.join(", ") }
        "Cripta: #{statistics.crypt.total} cartas, capacidade média #{statistics.crypt.capacity_average}, " \
          "clãs: #{counts.(statistics.crypt.clans)}. Biblioteca: #{statistics.library.total} cartas, " \
          "tipos: #{counts.(statistics.library.types)}. Estratégia: #{@deck.effective_strategy&.name || "sem estratégia definida"}"
      end

      # A section smaller than its opening draw has no odds to state.
      def section(title, lines, draw)
        total = lines.sum(&:quantity)
        odds = total >= draw
        header = odds ? "#{title} (quantidade, carta, chance de vir ao menos uma na compra inicial de #{draw}):" :
                        "#{title} (menos de #{draw} cartas, sem chance de compra inicial):"
        rows = lines.map do |line|
          row = "#{line.quantity}x #{Catalog::CardReference.label(line.card)}"
          next row unless odds

          chance = Deck::Hypergeometric.at_least(population: total, successes: line.quantity, draws: draw, at_least: 1)
          "#{row} #{(chance * 100).round}%"
        end
        [ header, *rows ].join("\n")
      end
  end
end
