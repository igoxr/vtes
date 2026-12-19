module StrategyConfigHelper
  # Replaces whatever strategy configuration the database holds (bin/ci seeds
  # the main test database) with the approved seed. Runs inside the test
  # transaction, which undoes it.
  def reset_strategy_config!
    Twda::Deck.update_all(auto_strategy_id: nil)
    Strategy::CorrectionAudit.delete_all
    Twda::StrategyCorrection.delete_all
    Strategy::SignatureCard.delete_all
    Strategy::CryptRequirement.delete_all
    Strategy::ComboSignature.delete_all
    Strategy::Signal.delete_all
    Strategy::Setting.delete_all
    Strategy.delete_all
    Strategy::Seed.call
  end

  def strategy(key) = Strategy.find_by!(key:)
end

ActiveSupport.on_load(:active_support_test_case) do
  include StrategyConfigHelper
end
