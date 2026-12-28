class Banlist
  class Entry < ApplicationRecord
    self.table_name = "banlist_entries"

    belongs_to :banlist
    belongs_to :card
  end
end
