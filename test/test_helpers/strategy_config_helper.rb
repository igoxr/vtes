module StrategyConfigHelper
  # Replaces whatever strategy configuration the database holds (bin/ci seeds
  # the main test database) with the approved seed. Runs inside the test
  # transaction, which undoes it.
  def reset_strategy_config!
    Twda::Deck.update_all(auto_strategy_id: nil)
    Deck.update_all(auto_strategy_id: nil, strategy_corrected: false, corrected_strategy_id: nil)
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

  # Cards of a legal Bleed deck, with explicit IDs: 12 crypt copies of one
  # group-3 vampire, 20 "+1 bleed" copies and 40 filler masters (60 library).
  def strategy_deck_cards
    @strategy_deck_cards ||= {
      vampire: Card.create!(id: 200_901, kind: :crypt, name: "Strategy Vampire", card_type: "Vampire", crypt_group: "3", capacity: 5),
      bleed: Card.create!(id: 100_901, kind: :library, name: "Strategy Bleed", card_type: "Action", text: "+1 bleed."),
      filler: Card.create!(id: 100_902, kind: :library, name: "Strategy Filler", card_type: "Master", text: "Unique.")
    }
  end

  def bleed_deck_quantities
    cards = strategy_deck_cards
    { cards[:vampire].id => 12, cards[:bleed].id => 20, cards[:filler].id => 40 }
  end

  # Stands in for a compiled signal regex: matching a text that holds `trigger`
  # times out, as a catastrophic pattern would, without the wait.
  TimingOutRegexp = Data.define(:regexp, :trigger) do
    def match?(text)
      raise Regexp::TimeoutError if text.include?(trigger)

      regexp.match?(text)
    end
  end

  # For the block, the text signals with these patterns time out on a card text
  # holding the trigger: { pattern => trigger }.
  def with_timing_out_signals(triggers)
    original = Strategy::Config::Matcher.method(:build)
    Strategy::Config::Matcher.define_singleton_method(:build) do |signal|
      matcher = original.call(signal)
      trigger = signal.source == "text" && triggers[signal.pattern]
      trigger ? matcher.with(pattern: TimingOutRegexp.new(matcher.pattern, trigger)) : matcher
    end
    yield
  ensure
    Strategy::Config::Matcher.define_singleton_method(:build, original)
  end

  # Makes Strategy::Config.load raise for the block, as any classifier failure would.
  def with_failing_strategy_config
    original = Strategy::Config.method(:load)
    Strategy::Config.define_singleton_method(:load) { raise "classifier boom" }
    yield
  ensure
    Strategy::Config.define_singleton_method(:load, original)
  end
end

ActiveSupport.on_load(:active_support_test_case) do
  include StrategyConfigHelper
end
