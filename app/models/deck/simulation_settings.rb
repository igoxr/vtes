class Deck
  # The simulator's limits and tolerance, from the environment (SIM-20..22, SIM-26..28).
  class SimulationSettings
    DEFAULTS = {
      "DECK_SIM_SAMPLES_DEFAULT" => 10_000,
      "DECK_SIM_SAMPLES_MIN" => 1_000,
      "DECK_SIM_SAMPLES_MAX" => 100_000,
      "DECK_SIM_TOLERANCE_POINTS" => 2,
      "DECK_SIM_MAX_SECTION_CARDS" => 200,
      "DECK_SIM_MAX_DISTINCT_CARDS" => 200,
      "DECK_SIM_CRYPT_MIN_CARDS" => 4
    }.freeze
    # The crypt draw takes 4 cards, so a smaller minimum would draw a short hand.
    FLOORS = { "DECK_SIM_CRYPT_MIN_CARDS" => Simulator::CRYPT_DRAW }.freeze
    SAMPLE_KEYS = %w[DECK_SIM_SAMPLES_MIN DECK_SIM_SAMPLES_DEFAULT DECK_SIM_SAMPLES_MAX].freeze

    Settings = Data.define(:default_samples, :min_samples, :max_samples, :tolerance_points,
                           :max_section_cards, :max_distinct_cards, :crypt_min_cards)

    def self.current = from_env(ENV)

    def self.from_env(env, logger: Rails.logger)
      values = DEFAULTS.to_h { |name, default| [ name, read(env, name, default, logger) ] }

      min, default, max = values.values_at(*SAMPLE_KEYS)
      unless min <= default && default <= max
        logger.warn("#{SAMPLE_KEYS.join(", ")}: exigido mínimo <= padrão <= máximo; usando os valores padrão")
        values.merge!(DEFAULTS.slice(*SAMPLE_KEYS))
      end

      Settings.new(default_samples: values["DECK_SIM_SAMPLES_DEFAULT"], min_samples: values["DECK_SIM_SAMPLES_MIN"],
                   max_samples: values["DECK_SIM_SAMPLES_MAX"], tolerance_points: values["DECK_SIM_TOLERANCE_POINTS"],
                   max_section_cards: values["DECK_SIM_MAX_SECTION_CARDS"], max_distinct_cards: values["DECK_SIM_MAX_DISTINCT_CARDS"],
                   crypt_min_cards: values["DECK_SIM_CRYPT_MIN_CARDS"])
    end

    # Unset or blank is the default, silently; anything but a positive integer is logged (SIM-21).
    def self.read(env, name, default, logger)
      text = env[name]
      return default if text.blank?

      value = Integer(text, 10, exception: false)
      floor = FLOORS.fetch(name, 1)
      return value if value && value >= floor

      logger.warn("#{name}: #{text.inspect} não é um inteiro positivo#{" a partir de #{floor}" if floor > 1}; usando #{default}")
      default
    end
    private_class_method :read
  end
end
