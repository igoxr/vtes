module Catalog
  # The authoritative CAT-27 expansion options and the explicit alias table
  # that resolves source sets (and V5 segments) to them (CAT-30, CAT-32,
  # CAT-33, D4/Q18, D5/Q19). Keys never come from Abbrev plus a year.
  module Expansions
    OPTIONS = %w[
      ANY BCP PROMO POD 5TH26 NB26 5TH25-SAB NB25 5TH25-HEC 5TH24-LAS 30TH 5TH24-CMP NB23 EOG SOB FOL NB22
      5TH21 UNL 5TH20 FB 25TH SP19 ANT19 HTB18 KOT18 LK ANT17 AU TU DM HTB10 EK KOT08 TR BSC LOTN SOC 3RD
      NOR LOB KMW 10TH GEH BH ANA CE BL FN SW SAB AH DS VTES JYH
    ].freeze

    GROUP_KEYS = %w[ANY BCP PROMO POD].freeze
    # D5/Q19=A: the specific options from 5TH26 down to ANT17, plus PROMO; POD excluded.
    BCP_KEYS = (OPTIONS[OPTIONS.index("5TH26")..OPTIONS.index("ANT17")] + %w[PROMO]).freeze

    # `abbrev`: String (exact), Regexp, or nil (match by name only).
    # `full_name` (String or Array) and `year` are guards against homonyms.
    # `segments` / `except_segments` narrow the rule to some segment codes.
    Rule = Data.define(:keys, :abbrev, :full_name, :year, :segments, :except_segments) do
      def initialize(keys:, abbrev:, full_name: nil, year: nil, segments: nil, except_segments: nil)
        super
      end

      def matches_set?(abbrev:, full_name:, release_date:)
        matches_abbrev?(abbrev) && matches_name?(full_name) && (year.nil? || release_date&.year == year)
      end

      def matches_segment?(code)
        return true if code.nil?
        return segments.include?(code) if segments

        except_segments.nil? || !except_segments.include?(code)
      end

      private

      def matches_abbrev?(value)
        case abbrev
        when nil then true
        when Regexp then abbrev.match?(value.to_s)
        else abbrev == value
        end
      end

      def matches_name?(value)
        full_name.nil? || Array(full_name).any? { |name| name.casecmp?(value.to_s.strip) }
      end
    end

    V5_SEGMENTS = {
      "5TH20" => %w[PM PN PTo PTr PV],
      "5TH24-LAS" => %w[PL],
      "5TH25-HEC" => %w[PH],
      "5TH26" => %w[SoNY NBr]
    }.freeze
    LISTED_V5_SEGMENTS = V5_SEGMENTS.values.flatten.freeze

    def self.rule(keys, abbrev, full_name = nil, year = nil, **narrowing)
      Rule.new(keys: Array(keys), abbrev:, full_name:, year:, **narrowing)
    end
    private_class_method :rule

    ALIASES = [
      rule("PROMO", /\APromo(-\d{8})?\z/i),
      rule("POD", "POD"),
      rule("5TH26", "SoNY", "Secrets of New York", 2026),
      rule("5TH26", "NBr", "Noites Brasileiras", 2026),
      rule("5TH26", nil, "Fifth Edition (SoNY & NBr)"),
      rule("5TH26", "V5", "Fifth Edition", 2020, segments: V5_SEGMENTS["5TH26"]),
      rule("5TH25-SAB", "SV5", "Sabbat V5", 2025),
      rule("5TH25-SAB", nil, [ "Sabbat Paths", "Fifth Edition (Sabbat)" ], 2025),
      rule("NB25", "NB3", "New Blood III", 2025),
      rule("5TH25-HEC", "V5", "Fifth Edition", 2020, segments: V5_SEGMENTS["5TH25-HEC"]),
      rule("5TH24-LAS", "V5", "Fifth Edition", 2020, segments: V5_SEGMENTS["5TH24-LAS"]),
      rule("30TH", "30th", "Thirtieth Anniversary", 2024),
      rule("5TH24-CMP", "V5C", "Fifth Edition (Companion)", 2024),
      rule("NB23", "NB2", "New Blood II", 2023),
      rule("EOG", "EoG", "Echoes of Gehenna", 2023),
      rule("SOB", "SoB", "Shadows of Berlin", 2023),
      rule("FOL", "FoL", "Fall of London", 2022),
      rule("NB22", "NB", "New Blood", 2022),
      rule("5TH21", "V5A", "Fifth Edition (Anarch)", 2021),
      # Any V5 segment outside the Q18 list lands here (and the import warns).
      rule("5TH20", "V5", "Fifth Edition", 2020,
           except_segments: V5_SEGMENTS.except("5TH20").values.flatten),
      rule("FB", "FB", "First Blood", 2019),
      rule("25TH", "25th", "Twenty-Fifth Anniversary", 2019),
      rule("SP19", "SP", "Sabbat Preconstructed", 2019),
      rule(%w[HTB10 HTB18], "HttB", "Heirs to the Blood", 2010),
      rule(%w[KOT08 KOT18], "KoT", "Keepers of Tradition", 2008),
      rule("LK", "LK", "Lost Kindred", 2018),
      rule("ANT17", "Anthology", "Anthology", 2017),
      rule("ANT17", "BAnt"),
      rule("ANT17", nil, "Berlin Anthology"),
      rule("AU", "AU", "Anarch Unbound", 2016),
      rule("TU", "TU", "The Unaligned", 2014),
      rule("DM", "DM", "Danse Macabre", 2013),
      rule("EK", "EK", "Ebony Kingdom", 2009),
      rule("TR", "TR", "Twilight Rebellion", 2008),
      rule("BSC", "BSC", "Blood Shadowed Court", 2008),
      rule("LOTN", "LotN", "Lords of the Night", 2007),
      rule("SOC", "SoC", "Sword of Caine", 2007),
      rule("3RD", "Third", "Third Edition", 2006),
      rule("NOR", "NoR", "Nights of Reckoning", 2006),
      rule("LOB", "LoB", "Legacies of Blood", 2005),
      rule("KMW", "KMW", "Kindred Most Wanted", 2005),
      rule("10TH", "Tenth", "Tenth Anniversary", 2004),
      rule("GEH", "Gehenna", "Gehenna", 2004),
      rule("BH", "BH", "Black Hand", 2003),
      rule("ANA", "Anarchs", "Anarchs", 2003),
      rule("CE", "CE", "Camarilla Edition", 2002),
      rule("BL", "BL", "Bloodlines", 2001),
      rule("FN", "FN", "Final Nights", 2001),
      rule("SW", "SW", "Sabbat War", 2000),
      rule("SAB", "Sabbat", "Sabbat", 1996),
      rule("AH", "AH", "Ancient Hearts", 1996),
      rule("DS", "DS", "Dark Sovereigns", 1995),
      rule("VTES", "VTES", "Vampire: The Eternal Struggle", 1995),
      rule("JYH", "Jyhad", "Jyhad", 1994)
    ].freeze

    # Canonical keys of a source set, or of one of its segments; [] when the
    # set has no alias (Q17=A: visible only under ANY).
    def self.keys_for(abbrev:, full_name:, release_date:, segment: nil)
      rules_for(abbrev:, full_name:, release_date:)
        .select { |rule| rule.matches_segment?(segment) }
        .flat_map(&:keys).uniq
    end

    # [[card_set_id, codes | nil, except_codes | nil], ...] for the selected
    # keys; nil means "no filter" (ANY). Unknown or sourceless keys add nothing.
    def self.conditions_for(keys, card_sets)
      keys = Array(keys)
      return nil if keys.include?("ANY")

      wanted = keys.flat_map { |key| key == "BCP" ? BCP_KEYS : [ key ] }
      card_sets.flat_map do |set|
        rules = rules_for(abbrev: set.abbrev, full_name: set.full_name, release_date: set.release_date)
                  .select { |rule| rule.keys.intersect?(wanted) }
        next [] if rules.empty?
        next [ [ set.id, nil, nil ] ] if rules.any? { |rule| rule.segments.nil? && rule.except_segments.nil? }

        rules.map { |rule| [ set.id, rule.segments, rule.except_segments ] }.uniq
      end
    end

    def self.unmapped(card_sets)
      card_sets.select { |set| keys_for(abbrev: set.abbrev, full_name: set.full_name, release_date: set.release_date).empty? }
               .map(&:abbrev)
    end

    def self.unlisted_v5_segments(codes)
      codes.reject { |code| LISTED_V5_SEGMENTS.include?(code) }.uniq
    end

    def self.rules_for(abbrev:, full_name:, release_date:)
      ALIASES.select { |rule| rule.matches_set?(abbrev:, full_name:, release_date:) }
    end
    private_class_method :rules_for
  end
end
