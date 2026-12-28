# The banned cards, in append-only versions fed by the catalog import. It is the
# only source of bans (AD-063).
class Banlist < ApplicationRecord
  # No banlist has been loaded yet, so nothing can be judged as allowed (FMT-28).
  class NotLoaded < StandardError; end

  has_many :entries, class_name: "Banlist::Entry", dependent: :restrict_with_exception

  def self.current = find_by(current: true)

  # IDs of the cards banned now; none without a banlist.
  def self.banned_card_ids = current&.active_years&.keys || []

  def self.current! = current || raise(NotLoaded, "no banlist loaded: import the catalog first")

  # Whether the card was banned when an event of that year was played (FMT-24):
  # banned in an earlier year and not lifted by it.
  def banned_in?(card_id, event_year)
    @history ||= entries.to_a.group_by(&:card_id)
    @history.fetch(card_id, []).any? { _1.banned_year < event_year && (_1.lifted_year.nil? || _1.lifted_year > event_year) }
  end

  # { card_id => year } of the cards banned now.
  def active_years
    @active_years ||= entries.where(lifted_year: nil).pluck(:card_id, :banned_year).to_h
  end
end
