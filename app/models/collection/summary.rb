module Collection
  # Totals of the whole collection of a user (LAY-40), never of a page of it: one grouped query
  # over the items, their cards and sets. Read only.
  class Summary
    Row = Data.define(:kind, :card_id, :set, :release_date, :copies)

    def initialize(user)
      columns = [ "cards.kind", "cards.id", "card_sets.abbrev", "card_sets.release_date" ]
      @rows = user.collection_items.joins(printing: [ :card, :card_set ]).group(*columns)
                  .pluck(*columns, Arel.sql("SUM(collection_items.quantity)")).map { Row.new(*_1) }
    end

    def total_copies = @rows.sum(&:copies)
    def crypt_copies = copies_of("crypt")
    def library_copies = copies_of("library")

    # Whole percentages that add up to 100; both are zero for an empty collection.
    def crypt_share = total_copies.zero? ? 0 : (crypt_copies * 100.0 / total_copies).round
    def library_share = total_copies.zero? ? 0 : 100 - crypt_share

    def unique_cards = @rows.map(&:card_id).uniq.size

    # Abbreviations of the distinct sets, oldest first.
    def sets
      @rows.sort_by { [ _1.release_date ? 0 : 1, _1.release_date.to_s, _1.set ] }.map(&:set).uniq
    end

    private
      def copies_of(kind) = @rows.select { _1.kind == kind }.sum(&:copies)
  end
end
