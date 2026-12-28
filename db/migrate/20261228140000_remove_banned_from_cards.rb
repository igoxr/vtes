class RemoveBannedFromCards < ActiveRecord::Migration[8.1]
  def up
    # First, so that a mismatch leaves both the column and the trait (FMT-31).
    Banlist::ColumnParity.check!(select_rows("SELECT id, banned FROM cards WHERE banned IS NOT NULL").to_h)

    execute "DELETE FROM card_attributes WHERE category = 'trait' AND value = 'banned'"
    remove_column :cards, :banned
  end

  def down
    raise ActiveRecord::IrreversibleMigration, "card bans live in the banlist tables only (AD-067)"
  end
end
