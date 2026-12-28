module Catalog
  # The normalized, validated content of one VEKN ZIP, ready to be applied.
  # Lookups are referenced by natural key (set abbrev, clan/type/artist name,
  # discipline abbrev); cards by their VEKN ID.
  Dataset = Data.define(
    :sets, :cards, :clans, :card_types, :artists, :disciplines,
    :card_clans, :card_card_types, :card_artists, :card_disciplines,
    :card_discipline_requirements, :card_attributes, :printings, :bans,
    :errors, :warnings
  ) do
    def success? = errors.empty?
  end
end
