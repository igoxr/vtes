module Catalog
  # Groups the printings of a Catalog::Dataset into bundles/precons (AD-046):
  # each (set abbrev, segment code) outside the booster rarities C U R V and
  # outside print-on-demand. VEKN: a code "not followed by a number" means
  # one copy, and for fixed content "the number indicates the number of
  # copies", so a missing quantity is 1. A segment with any other quantity
  # (`½`) has no identifiable list: the product is not published (Q10).
  # Pure Ruby: no database access.
  module Precons
    PRINT_ON_DEMAND = "POD".freeze

    Result = Data.define(:products, :errors, :warnings)

    def self.build(printings)
      groups = Hash.new { |hash, key| hash[key] = Hash.new(0) }
      unpublished = Set.new

      printings.each do |printing|
        next if printing[:abbrev] == PRINT_ON_DEMAND

        printing[:segments].each do |code, quantity|
          next if code.empty? || PrintingSegment::RARITY_CODES.include?(code)

          key = [ printing[:abbrev], code ]
          copies = quantity.nil? ? 1 : Integer(quantity, 10, exception: false)
          copies ? groups[key][printing[:card_id]] += copies : unpublished << key
        end
      end

      products = groups.except(*unpublished).map do |(abbrev, code), cards|
        { abbrev:, code:, slug: "#{abbrev}-#{code}".parameterize, cards: }
      end
      Result.new(
        products:,
        errors: products.group_by { _1[:slug] }.select { _2.size > 1 }.keys
                        .map { ImportError.new(key: :duplicate_precon_slug, value: _1) },
        warnings: unpublished.map { |abbrev, code| ImportError.new(key: :unpublished_precon, value: "#{abbrev}:#{code}") }
      )
    end
  end
end
