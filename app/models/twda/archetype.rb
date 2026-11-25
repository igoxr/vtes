module Twda
  # Deterministic archetype of a deck (Q5-A, TWDA-19/20), from its resolved crypt
  # lines only. The dominant clan has the most crypt copies (a multi-clan card
  # counts for each clan); a tie goes to the normalized clan name. A discipline
  # (either level) is a tag when at least half of the dominant clan's copies have
  # it. No clan at all yields no clan, no tags and no label ("Sem clã").
  module Archetype
    NONE = { clan: nil, tags: [], label: nil }.freeze

    # crypt_lines: [[card_id, count], ...]; clans_by_card: { card_id => [name] };
    # disciplines_by_card: { card_id => [abbrev] }.
    def self.call(crypt_lines, clans_by_card:, disciplines_by_card:)
      copies = Hash.new(0)
      crypt_lines.each { |card_id, count| clans_by_card.fetch(card_id, []).uniq.each { copies[_1] += count } }
      return NONE if copies.empty?

      clan = copies.min_by { |name, total| [ -total, I18n.transliterate(name).downcase, name ] }.first
      members = crypt_lines.select { |card_id, _| clans_by_card.fetch(card_id, []).include?(clan) }
      total = members.sum { _2 }

      with = Hash.new(0)
      members.each { |card_id, count| disciplines_by_card.fetch(card_id, []).uniq.each { with[_1] += count } }
      tags = with.select { |_, count| 2 * count >= total }.keys.sort_by { [ _1.downcase, _1 ] }

      { clan:, tags:, label: tags.empty? ? clan : "#{clan} (#{tags.join(' ')})" }
    end
  end
end
