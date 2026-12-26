module Catalog
  module Search
    # Printing filters (CAT-25, CAT-27, CAT-30, CAT-33). The selected
    # expansion keys resolve through Catalog::Expansions into (set, segment)
    # conditions on printings; set modes and print status compare the CSV
    # release_date of the resolved sets (D6/Q20=B), and undated sets take no
    # part in the comparisons.
    module PrintingFilters
      KEYS = %w[expansions precons artists].freeze
      PRECON = /\A(\d+):([A-Za-z]+)\z/
      SET_MODES = %w[any only newer older not_newer not_older].freeze
      PRINT_STATUSES = %w[first reprint].freeze

      def self.apply(relation, criteria)
        relation = expansions(relation, criteria) if criteria["expansions"]
        relation = precons(relation, criteria["precons"]) if criteria["precons"]
        relation = artists(relation, criteria["artists"]) if criteria["artists"]
        relation
      end

      def self.expansions(relation, criteria)
        conditions = Expansions.conditions_for(criteria["expansions"], CardSet.all)
        return relation if conditions.nil?
        return relation.none if conditions.empty?

        selected = selected_printings(conditions)
        dates = CardSet.where(id: conditions.map(&:first)).where.not(release_date: nil).pluck(:release_date)
        relation = set_mode(relation, selected, dates, criteria["set_mode"])
        criteria["print_status"] ? print_status(relation, selected, criteria["print_status"]) : relation
      end

      # SQL over `printings`: the printing is in one of the resolved sets,
      # narrowed to the listed segment codes (or away from the excluded ones).
      def self.selected_printings(conditions)
        conditions.map { |set_id, codes, except_codes|
          parts = [ sanitize([ "printings.card_set_id = ?", set_id ]) ]
          parts << sanitize([ "EXISTS (#{SEGMENTS} AND printing_segments.code IN (?))", codes ]) if codes
          parts << sanitize([ "EXISTS (#{SEGMENTS} AND printing_segments.code NOT IN (?))", except_codes ]) if except_codes
          "(#{parts.join(" AND ")})"
        }.join(" OR ")
      end
      SEGMENTS = "SELECT 1 FROM printing_segments WHERE printing_segments.printing_id = printings.id".freeze

      def self.set_mode(relation, selected, dates, mode)
        dated = Printing.active.joins(:card_set).where.not(card_sets: { release_date: nil })
        case mode
        when "only"
          relation.where(id: Printing.active.where(selected).select(:card_id))
                  .where.not(id: Printing.active.where.not(selected).select(:card_id))
        when "newer", "older", "not_newer", "not_older"
          return relation.none if dates.empty?

          by_date(relation, dated, dates, mode)
        else
          relation.where(id: Printing.active.where(selected).select(:card_id))
        end
      end

      def self.by_date(relation, dated, dates, mode)
        case mode
        when "newer" then relation.where(id: dated.where(card_sets: { release_date: dates.min.. }).select(:card_id))
        when "older" then relation.where(id: dated.where(card_sets: { release_date: ..dates.max }).select(:card_id))
        when "not_newer"
          relation.where(id: dated.select(:card_id))
                  .where.not(id: dated.where("card_sets.release_date > ?", dates.max).select(:card_id))
        when "not_older"
          relation.where(id: dated.select(:card_id))
                  .where.not(id: dated.where("card_sets.release_date < ?", dates.min).select(:card_id))
        end
      end

      # first: a dated selected printing with no earlier printing of the card;
      # reprint: a dated selected printing with an earlier one.
      def self.print_status(relation, selected, status)
        earlier = <<~SQL.squish
          EXISTS (SELECT 1 FROM printings earlier
                  JOIN card_sets earlier_sets ON earlier_sets.id = earlier.card_set_id
                  WHERE earlier.card_id = printings.card_id
                    AND earlier.retired_at IS NULL
                    AND earlier_sets.release_date < card_sets.release_date)
        SQL
        matches = Printing.active.joins(:card_set).where(selected).where.not(card_sets: { release_date: nil })
        matches = status == "first" ? matches.where.not(earlier) : matches.where(earlier)
        relation.where(id: matches.select(:card_id))
      end

      # "<card_set_id>:<code>" of a precon segment (outside C U R V); a
      # malformed value matches nothing.
      def self.precons(relation, values)
        pairs = values.filter_map { PRECON.match(_1)&.captures }.reject { |_, code| PrintingSegment::RARITY_CODES.include?(code) }
        return relation.none if pairs.empty?

        matches = pairs.map { |set_id, code|
          Printing.active.joins(:printing_segments).where(card_set_id: set_id.to_i, printing_segments: { code: })
        }.reduce(:or)
        relation.where(id: matches.select(:card_id))
      end

      # Card-level artists (artists.id).
      def self.artists(relation, values)
        relation.where(id: CardArtist.where(artist_id: CardConditions.integers(values)).select(:card_id))
      end

      def self.sanitize(sql) = ActiveRecord::Base.sanitize_sql_array(sql)
      private_class_method :sanitize, :set_mode, :by_date, :print_status, :selected_printings,
                           :expansions, :precons, :artists
    end
  end
end
