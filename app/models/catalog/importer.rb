module Catalog
  # Reads, validates and applies a VEKN ZIP. Nothing is written unless the
  # whole file is valid; the write is one transaction that upserts by natural
  # key (stable IDs, CAT-04) and retires the cards and printings that left the
  # source (SRC-04). Precons that left it are deleted (SRC-27).
  class Importer
    LOCK_KEY = 7_420_011_001

    def initialize(path)
      @path = path
    end

    def call
      contents = Archive.read(@path)
      return ImportResult.failure(contents.errors, contents.warnings) unless contents.success?

      tables = contents.entries.to_h { |name, bytes| [ name, CsvTable.parse(name, bytes) ] }
      warnings = contents.warnings + tables.values.flat_map(&:warnings)
      errors = tables.values.flat_map(&:errors)
      return ImportResult.failure(errors, warnings) if errors.any?

      dataset = DatasetBuilder.new(tables).build
      warnings += dataset.warnings
      return ImportResult.failure(dataset.errors, warnings) unless dataset.success?

      precons = Precons.build(dataset.printings)
      warnings += precons.warnings
      return ImportResult.failure(precons.errors, warnings) if precons.errors.any?

      apply(dataset, precons.products, warnings)
    end

    private

    def apply(dataset, precons, warnings)
      Card.transaction(requires_new: true) do
        unless Card.connection.select_value("SELECT pg_try_advisory_xact_lock(#{LOCK_KEY})")
          next ImportResult.failure([ ImportError.new(key: :import_in_progress) ], warnings)
        end

        refusal = missing_cards_error(dataset) || Banlist::Sync.check(dataset.bans)
        next ImportResult.failure([ refusal ], warnings) if refusal

        source = ::Source.fetch("vekn_cards")
        now = Time.current
        retired_before = Card.where.not(retired_at: nil).pluck(:id)
        set_ids = upsert_lookups(dataset)
        CardVersion.baseline!(source)
        upsert_cards(dataset, now)
        change = Banlist::Sync.apply(dataset.bans, dataset.cards.map { _1[:id] }, source_url: source.url)
        warnings += [ banlist_message(change) ] if change
        CardVersion.record!(dataset.cards, source:, now:)
        replace_card_joins(dataset)
        printing_count = replace_printings(dataset, set_ids, source, now)
        replace_precons(precons, set_ids)
        prune_lookups(dataset)
        recompute_search_columns
        warnings += reclassify_decks(change, retired_before)

        ImportResult.new(success: true, warnings:, errors: [], counts: {
          crypt: Card.active.crypt.count, library: Card.active.library.count, sets: dataset.sets.size, printings: printing_count
        })
      end
    end

    # A file lacking too many of the active cards is taken as truncated (SRC-17).
    def missing_cards_error(dataset)
      active = Card.active.pluck(:id)
      missing = active - dataset.cards.map { _1[:id] }
      return if missing.empty? || missing.size.fdiv(active.size) <= Rails.configuration.x.sources.max_card_drop

      ImportError.new(key: :too_many_cards_missing, value: "#{missing.size}/#{active.size}")
    end

    # Every deck after a new banlist; otherwise those holding a card this import
    # retired or brought back (FMT-26, FMT-27).
    def reclassify_decks(change, retired_before)
      retired_after = Card.where.not(retired_at: nil).pluck(:id)
      moved = (retired_after - retired_before) | (retired_before - retired_after)
      scope = change ? Deck.all : Deck.where(id: DeckCard.where(card_id: moved).select(:deck_id))
      timed_out = Deck::Reclassification.call(scope)
      timed_out |= Twda::StrategyClassification.reclassify_all! if change
      timed_out.map { ImportError.new(key: :signal_timeout, value: _1) }
    end

    # The cards banned and lifted by a new banlist version, by name (FMT-22).
    def banlist_message(change)
      names = Card.where(id: change.banned + change.lifted).pluck(:id, :name).to_h
      list = ->(ids) { ids.filter_map { names[_1] }.sort.join(", ").presence || "nenhuma" }
      ImportError.new(key: :banlist_changed, value: "banidas: #{list.(change.banned)}; liberadas: #{list.(change.lifted)}")
    end

    def upsert_lookups(dataset)
      upsert(CardSet, dataset.sets, unique_by: :abbrev)
      upsert(Discipline, dataset.disciplines.map { |abbrev, name| { abbrev:, name: } }, unique_by: :abbrev)
      upsert(Clan, dataset.clans.map { { name: _1 } }, unique_by: :name)
      upsert(CardType, dataset.card_types.map { { name: _1 } }, unique_by: :name)
      upsert(Artist, dataset.artists.map { { name: _1 } }, unique_by: :name)
      CardSet.pluck(:abbrev, :id).to_h
    end

    # An absent card keeps its first retirement date; one that returns loses it.
    def upsert_cards(dataset, now)
      upsert(Card, dataset.cards.map { _1.merge(retired_at: nil) }, unique_by: :id)
      Card.active.where.not(id: dataset.cards.map { _1[:id] }).update_all(retired_at: now)
    end

    # Join rows carry no identity of their own: replace those of the file's
    # cards wholesale. Retired cards keep theirs.
    def replace_card_joins(dataset)
      card_ids = dataset.cards.map { _1[:id] }
      [ CardClan, CardCardType, CardArtist, CardDiscipline, CardDisciplineRequirement, CardAttribute ].each do |join|
        join.where(card_id: card_ids).delete_all
      end

      clans = Clan.pluck(:name, :id).to_h
      types = CardType.pluck(:name, :id).to_h
      artists = Artist.pluck(:name, :id).to_h
      disciplines = Discipline.pluck(:abbrev, :id).to_h

      insert(CardClan, dataset.card_clans.map { |card_id, name| { card_id:, clan_id: clans.fetch(name) } })
      insert(CardCardType, dataset.card_card_types.map { |card_id, name| { card_id:, card_type_id: types.fetch(name) } })
      insert(CardArtist, dataset.card_artists.map { |card_id, name, position| { card_id:, artist_id: artists.fetch(name), position: } })
      insert(CardDiscipline, dataset.card_disciplines.map do |card_id, abbrev, level|
        { card_id:, discipline_id: disciplines.fetch(abbrev), level: }
      end)
      insert(CardDisciplineRequirement, dataset.card_discipline_requirements.map do |card_id, abbrev, group|
        { card_id:, discipline_id: disciplines.fetch(abbrev), group: }
      end)
      insert(CardAttribute, dataset.card_attributes.map { |card_id, category, value| { card_id:, category:, value: } })
    end

    # Printings are upserted by (card, set) so their IDs survive a reimport
    # (AD-005, F2); the segments of those in the file are replaced.
    def replace_printings(dataset, set_ids, source, now)
      previous = Printing.pluck(:external_id, :content_hash, :version, :collected_at).to_h { |id, *stored| [ id, stored ] }
      rows = dataset.printings.map do |printing|
        external_id = "#{printing[:card_id]}:#{printing[:abbrev]}"
        { card_id: printing[:card_id], card_set_id: set_ids.fetch(printing[:abbrev]), retired_at: nil }.merge(
          Sources::Provenance.columns(previous, source:, external_id:, content: { segments: printing[:segments] }, now:)
        )
      end
      upsert(Printing, rows, unique_by: %i[card_id card_set_id])
      wanted = rows.to_set { |row| [ row[:card_id], row[:card_set_id] ] }
      ids = Printing.pluck(:card_id, :card_set_id, :id).to_h { |card_id, set_id, id| [ [ card_id, set_id ], id ] }
                    .select { |key, _| wanted.include?(key) }
      Printing.active.where.not(id: ids.values).update_all(retired_at: now)
      PrintingSegment.where(printing_id: ids.values).delete_all

      insert(PrintingSegment, dataset.printings.zip(rows).flat_map do |printing, row|
        printing_id = ids.fetch([ row[:card_id], row[:card_set_id] ])
        printing[:segments].map.with_index(1) { |(code, quantity), position| { printing_id:, position:, code:, quantity: } }
      end)
      ids.size
    end

    # Precons are upserted by (set, code) so their IDs and slugs survive a
    # reimport (AD-046); their cards are replaced.
    def replace_precons(precons, set_ids)
      rows = precons.map { |precon| { card_set_id: set_ids.fetch(precon[:abbrev]), code: precon[:code], slug: precon[:slug] } }
      upsert(Precon, rows, unique_by: %i[card_set_id code])
      ids = Precon.pluck(:card_set_id, :code, :id).to_h { |set_id, code, id| [ [ set_id, code ], id ] }
                  .slice(*rows.map { |row| [ row[:card_set_id], row[:code] ] })
      Precon.where.not(id: ids.values).delete_all
      PreconCard.delete_all

      insert(PreconCard, precons.zip(rows).flat_map do |precon, row|
        precon_id = ids.fetch([ row[:card_set_id], row[:code] ])
        precon[:cards].map { |card_id, quantity| { precon_id:, card_id:, quantity: } }
      end)
    end

    # Only what left the file and no retired card, printing or precon still uses.
    def prune_lookups(dataset)
      CardSet.where.not(abbrev: dataset.sets.map { _1[:abbrev] })
             .where.not(id: Printing.select(:card_set_id)).where.not(id: Precon.select(:card_set_id)).delete_all
      Discipline.where.not(abbrev: dataset.disciplines.map(&:first))
                .where.not(id: CardDiscipline.select(:discipline_id))
                .where.not(id: CardDisciplineRequirement.select(:discipline_id)).delete_all
      Clan.where.not(name: dataset.clans).where.not(id: CardClan.select(:clan_id)).delete_all
      CardType.where.not(name: dataset.card_types).where.not(id: CardCardType.select(:card_type_id)).delete_all
      Artist.where.not(name: dataset.artists).where.not(id: CardArtist.select(:artist_id)).delete_all
    end

    def recompute_search_columns
      Card.update_all("name_search = unaccent(name), text_search = unaccent(text)")
    end

    def upsert(model, rows, **options)
      return [] if rows.empty?

      model.upsert_all(rows, **options)
    end

    def insert(model, rows)
      model.insert_all!(rows) if rows.any?
    end
  end
end
