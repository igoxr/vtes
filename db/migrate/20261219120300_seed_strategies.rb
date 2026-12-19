# Installs the approved strategy configuration on existing databases, after
# every table it needs exists. Strategy::Seed never overwrites: a key that
# already exists is skipped with its children.
class SeedStrategies < ActiveRecord::Migration[8.1]
  def up
    [ Strategy, Strategy::Signal, Strategy::Setting, Strategy::ComboSignature, Strategy::SignatureCard,
      Strategy::CryptRequirement ].each(&:reset_column_information)
    Strategy::Seed.call
  end

  def down
    # Configuration data stays: decks may reference it.
  end
end
