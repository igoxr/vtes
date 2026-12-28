class Deck
  # Recomputes the stored strategy of decks after what they are judged by
  # changed (FMT-27). Returns the signals that timed out; such a deck keeps what
  # it had and the operation goes on. It does not record a validation, so the
  # outdated warning still shows (FMT-06).
  class Reclassification
    def self.call(scope = Deck.all)
      timed_out = []
      scope.find_each do |deck|
        deck.with_lock { deck.reclassify_strategy! }
      rescue Strategy::SignalTimeout => timeout
        timed_out << timeout.signal_name
      end
      timed_out.uniq
    end
  end
end
