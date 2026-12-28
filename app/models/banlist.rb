# The banned cards, in append-only versions fed by the catalog import. It is the
# only source of bans (AD-063).
class Banlist < ApplicationRecord
  # No banlist has been loaded yet, so nothing can be judged as allowed (FMT-28).
  class NotLoaded < StandardError; end

  has_many :entries, class_name: "Banlist::Entry", dependent: :restrict_with_exception

  def self.current = find_by(current: true)

  def self.current! = current || raise(NotLoaded, "no banlist loaded: import the catalog first")

  # { card_id => year } of the cards banned now.
  def active_years
    @active_years ||= entries.where(lifted_year: nil).pluck(:card_id, :banned_year).to_h
  end
end
