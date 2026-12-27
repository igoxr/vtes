module Sources
  # Attaches the rulings and translations of a KRCG vtes.json to the catalog
  # cards by VEKN ID (SRC-07). Nothing is written unless the whole file is valid;
  # what left the file is retired, never deleted (SRC-16).
  class KrcgCardsImporter
    def initialize(path)
      @path = path
    end

    def call
      file = KrcgCards.read(@path)
      return ImportResult.failure(file.errors, file.warnings) unless file.success?

      apply(file.cards)
    end

    private

    def apply(cards)
      Card.transaction(requires_new: true) do
        unless Card.connection.select_value("SELECT pg_try_advisory_xact_lock(#{Catalog::Importer::LOCK_KEY})")
          next ImportResult.failure([ Catalog::ImportError.new(key: :import_in_progress) ])
        end

        too_many_missing = missing_cards_error(cards)
        next ImportResult.failure([ too_many_missing ]) if too_many_missing

        source = Source.fetch("krcg_vtes")
        now = Time.current
        ids = Card.pluck(:id).to_set
        known, unknown = cards.partition { ids.include?(_1[:id]) }
        CardRuling.sync!(known.flat_map { _1[:rulings] }, source:, now:)
        CardTranslation.sync!(known.flat_map { _1[:translations] }, source:, now:)

        ImportResult.new(success: true, errors: [],
                         warnings: unknown.map { Catalog::ImportError.new(key: :unknown_card, card_id: _1[:id]) },
                         counts: { cards: known.size, rulings: CardRuling.where(current: true).count,
                                   translations: CardTranslation.where(current: true).count })
      end
    end

    # A file lacking too many of the active cards is taken as truncated (SRC-17).
    def missing_cards_error(cards)
      active = Card.active.pluck(:id)
      missing = active - cards.map { _1[:id] }
      return if missing.empty? || missing.size.fdiv(active.size) <= Rails.configuration.x.sources.max_card_drop

      Catalog::ImportError.new(key: :too_many_cards_missing, value: "#{missing.size}/#{active.size}")
    end
  end
end
