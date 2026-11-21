module Catalog
  # Parses the VEKN `Set` column: comma-separated tokens `Abbrev[:seg/seg]`,
  # each segment a code plus an optional quantity (digits or `½`).
  module SetField
    class Invalid < StandardError; end

    Token = Data.define(:abbrev, :segments)
    Segment = Data.define(:code, :quantity)

    ABBREV = /\A[A-Za-z0-9-]+\z/
    SEGMENT = /\A([A-Za-z]*)(\d+|½)?\z/

    def self.parse(value)
      tokens = {}
      value.to_s.split(",").map(&:strip).reject(&:empty?).each do |token|
        abbrev, separator, rest = token.partition(":")
        raise Invalid, token unless abbrev.match?(ABBREV)

        segments = separator.empty? ? [ "" ] : rest.split("/", -1)
        (tokens[abbrev] ||= []).concat(segments.map { |segment| parse_segment(segment.strip, token) })
      end
      tokens.map { |abbrev, segments| Token.new(abbrev:, segments:) }
    end

    def self.parse_segment(segment, token)
      match = SEGMENT.match(segment) or raise Invalid, token
      Segment.new(code: match[1], quantity: match[2])
    end
    private_class_method :parse_segment
  end
end
