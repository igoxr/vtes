module Catalog
  # Builds the sect/title/trait rows of a card from structured source data
  # only; card text never creates traits (CAT-26).
  module AttributeClassifier
    CRYPT_SECTS = %w[camarilla sabbat laibon independent anarch].freeze
    LIBRARY_SECTS = (CRYPT_SECTS + %w[imbued]).freeze
    TITLES = [ "primogen", "prince", "justicar", "inner circle", "baron", "bishop", "archbishop", "priscus",
               "cardinal", "regent", "magaji", "titled", "city title" ].freeze

    # Type=Imbued wins; otherwise the first word of the text header, after an
    # optional "Advanced, ", checked against CRYPT_SECTS (CAT-29). Markup around
    # that word (e.g. "{Anarch}:", "Independent{}:") is ignored.
    def self.crypt(type:, text:, title:, advanced:, banned:)
      attributes = []
      if type.to_s.strip.casecmp?("imbued")
        attributes << [ "sect", "imbued" ]
      else
        word = text.to_s.sub(/\A\s*Advanced,\s*/i, "")[/\A[^A-Za-z]*([A-Za-z]+)/, 1].to_s.downcase
        attributes << [ "sect", word ] if CRYPT_SECTS.include?(word)
      end
      attributes << [ "title", title.strip ] if title.present?
      attributes << [ "trait", "advanced" ] if advanced
      attributes << [ "trait", "banned" ] if banned.present?
      attributes
    end

    # Each Requirement item is a sect, a title or else a trait with its
    # official value (e.g. "non-anarch", "black hand").
    def self.library(requirement:, burn_option:, banned:)
      attributes = requirement.to_s.split(",").filter_map do |item|
        value = item.strip.squeeze(" ")
        next if value.empty?

        normalized = value.downcase
        if LIBRARY_SECTS.include?(normalized) then [ "sect", normalized ]
        elsif TITLES.include?(normalized) then [ "title", normalized ]
        else [ "trait", value ]
        end
      end
      attributes << [ "trait", "burn_option" ] if burn_option
      attributes << [ "trait", "banned" ] if banned.present?
      attributes.uniq
    end
  end
end
