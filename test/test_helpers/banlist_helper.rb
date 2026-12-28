module BanlistHelper
  # The state before the first catalog import: no banlist at all.
  def drop_banlists!
    Deck.update_all(validated_banlist_id: nil)
    Banlist::Entry.delete_all
    Banlist.delete_all
  end

  # Puts a card on the current banlist, the only source of bans (AD-067).
  def ban!(card, year = 2020, lifted: nil)
    Banlist.current.entries.create!(card:, banned_year: year, lifted_year: lifted)
  end
end

ActiveSupport.on_load(:active_support_test_case) do
  include BanlistHelper
end
