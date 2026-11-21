module Catalog
  # Fixed discipline code <-> name map (design R5) and the parsers for the
  # crypt (`ani AUS`) and library (`Potence & Presence`, `Spiritus/Animalism`)
  # formats. An unknown token fails the import, so the map gets updated.
  module Disciplines
    class Unknown < StandardError; end

    MAP = {
      "abo" => "Abombwe", "ani" => "Animalism", "aus" => "Auspex", "cel" => "Celerity",
      "chi" => "Chimerstry", "dai" => "Daimoinon", "def" => "Defense", "dem" => "Dementation",
      "dom" => "Dominate", "fli" => "Flight", "for" => "Fortitude", "inn" => "Innocence",
      "jud" => "Judgment", "mal" => "Maleficia", "mar" => "Martyrdom", "mel" => "Melpominee",
      "myt" => "Mytherceria", "nec" => "Necromancy", "obe" => "Obeah", "obf" => "Obfuscate",
      "obl" => "Oblivion", "obt" => "Obtenebration", "pot" => "Potence", "pre" => "Presence",
      "pro" => "Protean", "qui" => "Quietus", "red" => "Redemption", "san" => "Sanguinus",
      "ser" => "Serpentis", "spi" => "Spiritus", "str" => "Striga", "tem" => "Temporis",
      "tha" => "Thaumaturgy", "thn" => "Thanatosis", "val" => "Valeren", "ven" => "Vengeance",
      "vic" => "Vicissitude", "vis" => "Visceratika", "viz" => "Vision"
    }.freeze

    ABBREV_BY_NAME = MAP.invert.freeze
    NONE = "-none-".freeze

    # "ani AUS" -> [["ani", :inferior], ["aus", :superior]]
    def self.parse_crypt(value)
      value.to_s.split.filter_map do |token|
        next if token == NONE

        abbrev = token.downcase
        raise Unknown, token unless MAP.key?(abbrev)

        if token == abbrev then [ abbrev, :inferior ]
        elsif token == token.upcase then [ abbrev, :superior ]
        else raise Unknown, token
        end
      end
    end

    # "Spiritus/Animalism" -> [[1, "spi"], [2, "ani"]]; "Potence & Presence" -> [[1, "pot"], [1, "pre"]]
    def self.parse_library(value)
      return [] if value.to_s.strip.empty?

      value.split("/").each_with_index.flat_map do |group, index|
        group.split("&").map do |name|
          abbrev = ABBREV_BY_NAME[name.strip] or raise Unknown, name.strip
          [ index + 1, abbrev ]
        end
      end
    end
  end
end
