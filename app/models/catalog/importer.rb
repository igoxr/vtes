module Catalog
  # Reads, validates and applies a VEKN ZIP. Nothing is written unless the
  # whole file is valid; the write is one transaction that upserts by natural
  # key (stable IDs, CAT-04) and prunes what left the source (CAT-05).
  class Importer
    LOCK_KEY = 7_420_011_001
    # Tables whose RESTRICT foreign key stops a prune, and the error each reports.
    PRUNE_BLOCKERS = { "collection_items" => :printing_in_collection, "deck_cards" => :card_in_deck }.freeze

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

        source = ::Source.fetch("vekn_cards")
        now = Time.current
        set_ids = upsert_lookups(dataset)
        CardVersion.baseline!(source)
        upsert_cards(dataset)
        CardVersion.record!(dataset.cards, source:, now:)
        replace_card_joins(dataset)
        printing_count = replace_printings(dataset, set_ids, source, now)
        replace_precons(precons, set_ids)
        prune_lookups(dataset)
        recompute_search_columns

        ImportResult.new(success: true, warnings:, errors: [], counts: {
          crypt: Card.crypt.count, library: Card.library.count, sets: CardSet.count, printings: printing_count
        })
      end
    rescue ActiveRecord::InvalidForeignKey => error
      # The prune reached a printing some collection holds (AD-009) or a card some
      # deck holds (AD-010). The aborted transaction has rolled back by now, so
      # catalog, collections and decks are intact.
      problem = PRUNE_BLOCKERS.find { |table, _| error.message.include?(table) }
      raise unless problem

      ImportResult.failure([ ImportError.new(key: problem.last) ], warnings)
    end

    def upsert_lookups(dataset)
      upsert(CardSet, dataset.sets, unique_by: :abbrev)
      upsert(Discipline, dataset.disciplines.map { |abbrev, name| { abbrev:, name: } }, unique_by: :abbrev)
      upsert(Clan, dataset.clans.map { { name: _1 } }, unique_by: :name)
      upsert(CardType, dataset.card_types.map { { name: _1 } }, unique_by: :name)
      upsert(Artist, dataset.artists.map { { name: _1 } }, unique_by: :name)
      CardSet.pluck(:abbrev, :id).to_h
    end

    def upsert_cards(dataset)
      upsert(Card, dataset.cards, unique_by: :id)
      gone = Card.where.not(id: dataset.cards.map { _1[:id] })
      # SPEC_DEVIATION: design.md says no importer deletes card_versions.
      # Reason: S1 still prunes absent cards; S2 retires them and removes this line.
      CardVersion.where(card_id: gone).delete_all
      gone.delete_all
    end

    # Join rows carry no identity of their own: replace them wholesale.
    def replace_card_joins(dataset)
      [ CardClan, CardCardType, CardArtist, CardDiscipline, CardDisciplineRequirement, CardAttribute ].each(&:delete_all)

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
    # (AD-005, F2); their segments are replaced.
    def replace_printings(dataset, set_ids, source, now)
      previous = Printing.pluck(:external_id, :content_hash, :version, :collected_at).to_h { |id, *stored| [ id, stored ] }
      rows = dataset.printings.map do |printing|
        external_id = "#{printing[:card_id]}:#{printing[:abbrev]}"
        { card_id: printing[:card_id], card_set_id: set_ids.fetch(printing[:abbrev]) }.merge(
          Sources::Provenance.columns(previous, source:, external_id:, content: { segments: printing[:segments] }, now:)
        )
      end
      upsert(Printing, rows, unique_by: %i[card_id card_set_id])
      wanted = rows.to_set { |row| [ row[:card_id], row[:card_set_id] ] }
      ids = Printing.pluck(:card_id, :card_set_id, :id).to_h { |card_id, set_id, id| [ [ card_id, set_id ], id ] }
                    .select { |key, _| wanted.include?(key) }
      Printing.where.not(id: ids.values).delete_all
      PrintingSegment.delete_all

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

    def prune_lookups(dataset)
      CardSet.where.not(abbrev: dataset.sets.map { _1[:abbrev] }).delete_all
      Discipline.where.not(abbrev: dataset.disciplines.map(&:first)).delete_all
      Clan.where.not(name: dataset.clans).delete_all
      CardType.where.not(name: dataset.card_types).delete_all
      Artist.where.not(name: dataset.artists).delete_all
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
