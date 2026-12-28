module BanlistHelper
  # Puts a card on the current banlist, the only source of bans (AD-063).
  def ban!(card, year = 2020, lifted: nil)
    Banlist.current.entries.create!(card:, banned_year: year, lifted_year: lifted)
  end
end

ActiveSupport.on_load(:active_support_test_case) do
  include BanlistHelper
end
