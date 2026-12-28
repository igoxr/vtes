# Once, at deploy: the decks stored before this feature are judged again, so one
# that already held a retired card does not stay classified (FMT-26, FMT-27).
class ReclassifyDecksAfterFormats < ActiveRecord::Migration[8.1]
  def up
    Deck::Reclassification.call if Banlist.current
  end

  def down
  end
end
