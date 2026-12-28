module Twda
  # Imports the KRCG TWDA JSON. Nothing is written unless the whole file is valid
  # (Twda::Source); the write is one transaction under the catalog import lock,
  # so cards and archetypes are never read from a half-imported catalog. Events
  # and decks are upserted by their identity (stable IDs, TWDA-03); lines and
  # archetype tags have no identity of their own and are replaced wholesale;
  # whatever left the source is pruned.
  class Importer
    UPSERT_BATCH = 1_000
    INSERT_BATCH = 5_000
    UNRESOLVED_ORDER = %i[card_missing kind_mismatch].freeze

    def initialize(path)
      @path = path
    end

    def call
      source = Source.read(@path)
      return ImportResult.failure(source.errors, source.warnings) unless source.success?

      apply(source.dataset, source.warnings)
    end

    private

    def apply(dataset, warnings)
      Deck.transaction(requires_new: true) do
        unless Deck.connection.select_value("SELECT pg_try_advisory_xact_lock(#{Catalog::Importer::LOCK_KEY})")
          next ImportResult.failure([ ImportError.new(key: :import_in_progress) ], warnings)
        end

        partial = missing_decks_error(dataset)
        next ImportResult.failure([ partial ], warnings) if partial
        # Without a banlist no deck can be judged: nothing is written (FMT-28).
        next ImportResult.failure([ ImportError.new(key: :banlist_missing) ], warnings) unless Banlist.current

        catalog = load_catalog
        lines = resolve_lines(dataset.lines, catalog[:kinds])
        archetypes = lines.transform_values { classify(_1, catalog) }
        strategies, timeouts = classify_strategies(dataset, lines, catalog[:strategy])

        upsert_countries(dataset)
        upsert_events(dataset)
        removed = upsert_decks(dataset, archetypes, strategies, provenance(dataset))
        replace_lines(lines, archetypes)
        prune_orphans

        resolved = lines.values.flatten.count { _1[:card_id] }
        total = lines.values.sum(&:size)
        ImportResult.new(success: true, errors: [], warnings: warnings + timeouts + unresolved_warnings(lines), counts: {
          decks: dataset.decks.size, events: dataset.events.size, countries: dataset.countries.size,
          lines: total, resolved:, unresolved: total - resolved, removed:
        })
      end
    end

    # A file with too few decks compared with the published TWDA is taken as partial (SRC-15).
    def missing_decks_error(dataset)
      published = Deck.count
      lost = published - dataset.decks.size
      return if lost <= 0 || lost.fdiv(published) <= Rails.configuration.x.sources.twda_max_deck_drop

      ImportError.new(key: :too_many_decks_missing, value: dataset.decks.size, count: published)
    end

    # Three queries: every card's kind, and clans/disciplines (either level) of crypt cards;
    # plus the strategy config and every card's facts, loaded once (STRAT-08).
    def load_catalog
      crypt = Card.crypt.select(:id)
      {
        kinds: Card.pluck(:id, :kind).to_h,
        clans: group(CardClan.joins(:clan).where(card_id: crypt).pluck(:card_id, "clans.name")),
        disciplines: group(CardDiscipline.joins(:discipline).where(card_id: crypt).pluck(:card_id, "disciplines.abbrev")),
        strategy: StrategyClassification.new(config: Strategy::Config.load, facts: Strategy::CardFacts.load, banlist: Banlist.current!)
      }
    end

    def group(pairs) = pairs.group_by(&:first).transform_values { _1.map(&:last) }

    # A line links to the card only when the VEKN ID exists with the same kind (TWDA-06).
    def resolve_lines(lines_by_deck, kinds)
      lines_by_deck.transform_values do |lines|
        lines.map do |line|
          catalog_kind = kinds[line[:external_card_id]]
          card_id = catalog_kind == line[:kind] ? line[:external_card_id] : nil
          reason = (catalog_kind ? :kind_mismatch : :card_missing) unless card_id
          line.merge(card_id:, reason:)
        end
      end
    end

    def classify(lines, catalog)
      crypt = lines.select { _1[:kind] == "crypt" && _1[:card_id] }.map { [ _1[:card_id], _1[:count] ] }
      Archetype.call(crypt, clans_by_card: catalog[:clans], disciplines_by_card: catalog[:disciplines])
    end

    # [{ external_id => strategy ID or nil }, warnings]. A signal that times out
    # leaves the whole operation and every deck is classified again, so no deck
    # keeps a category that counted it (SRC-23).
    def classify_strategies(dataset, lines, classification)
      timeouts = []

      begin
        strategies = dataset.decks.to_h do |deck|
          event_date = dataset.events.fetch(deck[:event_key])[:date]
          [ deck[:external_id], classification.call(lines: lines.fetch(deck[:external_id]), event_date:) ]
        end
      rescue Strategy::SignalTimeout => timeout
        timeouts << ImportError.new(key: :signal_timeout, value: timeout.signal_name)
        classification = classification.without(timeout.matcher)
        retry
      end

      [ strategies, timeouts ]
    end

    def upsert_countries(dataset)
      upsert(Country, dataset.countries, unique_by: :code)
    end

    def upsert_events(dataset)
      country_ids = Country.pluck(:code, :id).to_h
      rows = dataset.events.values.map do |event|
        event.except(:country_code).merge(country_id: event[:country_code] && country_ids.fetch(event[:country_code]))
      end
      upsert(Event, rows, unique_by: :identity_key)
    end

    # external_id => provenance columns. The hash covers only what the source
    # says, never what the catalog resolves or derives from it (SRC-05).
    def provenance(dataset)
      source = ::Source.fetch("krcg_twda")
      previous = Deck.pluck(:external_id, :content_hash, :version, :collected_at).to_h { |id, *stored| [ id, stored ] }
      now = Time.current

      dataset.decks.to_h do |deck|
        external_id = deck[:external_id]
        content = deck.merge(event: dataset.events.fetch(deck[:event_key]), lines: dataset.lines.fetch(external_id))
        [ external_id, Sources::Provenance.columns(previous, source:, external_id:, content:, now:) ]
      end
    end

    # Returns how many decks left the source; their lines and tags cascade.
    def upsert_decks(dataset, archetypes, strategies, provenance)
      event_ids = Event.pluck(:identity_key, :id).to_h
      rows = dataset.decks.map do |deck|
        archetype = archetypes.fetch(deck[:external_id])
        deck.except(:event_key).merge(
          twda_event_id: event_ids.fetch(deck[:event_key]),
          archetype_clan: archetype[:clan], archetype_label: archetype[:label],
          auto_strategy_id: strategies.fetch(deck[:external_id]),
          **provenance.fetch(deck[:external_id])
        )
      end
      upsert(Deck, rows, unique_by: :external_id)
      Deck.where.not(external_id: rows.map { _1[:external_id] }).delete_all
    end

    def replace_lines(lines, archetypes)
      DeckCard.delete_all
      ArchetypeDiscipline.delete_all
      deck_ids = Deck.pluck(:external_id, :id).to_h

      insert(DeckCard, lines.flat_map do |external_id, deck_lines|
        deck_lines.map { _1.except(:reason).merge(twda_deck_id: deck_ids.fetch(external_id)) }
      end)
      insert(ArchetypeDiscipline, archetypes.flat_map do |external_id, archetype|
        archetype[:tags].map { { twda_deck_id: deck_ids.fetch(external_id), discipline_abbrev: _1 } }
      end)
    end

    def prune_orphans
      Event.where.not(id: Deck.select(:twda_event_id)).delete_all
      Country.where.not(id: Event.where.not(country_id: nil).select(:country_id)).delete_all
    end

    # One warning per unresolved card ID (and reason), with how many lines it left
    # unlinked, ordered by ID. Every one is kept; only printing is capped (TWDA-07).
    def unresolved_warnings(lines)
      unresolved = lines.values.flatten.select { _1[:reason] }
      unresolved.group_by { [ _1[:external_card_id], _1[:reason] ] }
                .sort_by { |(card_id, reason), _| [ card_id, UNRESOLVED_ORDER.index(reason) ] }
                .map do |(card_id, reason), group|
                  ImportError.new(key: reason, card_id:, value: group.first[:printed_name], count: group.size)
                end
    end

    def upsert(model, rows, **options)
      rows.each_slice(UPSERT_BATCH) { model.upsert_all(_1, **options) }
    end

    def insert(model, rows)
      rows.each_slice(INSERT_BATCH) { model.insert_all!(_1) }
    end
  end
end
