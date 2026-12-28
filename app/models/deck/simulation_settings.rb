class Deck
  # The simulator's sample limits and tolerance, from the environment (SIM-20..22).
  class SimulationSettings
    DEFAULTS = {
      "DECK_SIM_SAMPLES_DEFAULT" => 10_000,
      "DECK_SIM_SAMPLES_MIN" => 1_000,
      "DECK_SIM_SAMPLES_MAX" => 100_000,
      "DECK_SIM_TOLERANCE_POINTS" => 2
    }.freeze
    SAMPLE_KEYS = %w[DECK_SIM_SAMPLES_MIN DECK_SIM_SAMPLES_DEFAULT DECK_SIM_SAMPLES_MAX].freeze

    Settings = Data.define(:default_samples, :min_samples, :max_samples, :tolerance_points)

    def self.current = from_env(ENV)

    def self.from_env(env, logger: Rails.logger)
      values = DEFAULTS.to_h { |name, default| [ name, read(env, name, default, logger) ] }

      min, default, max = values.values_at(*SAMPLE_KEYS)
      unless min <= default && default <= max
        logger.warn("#{SAMPLE_KEYS.join(", ")}: exigido mínimo <= padrão <= máximo; usando os valores padrão")
        values.merge!(DEFAULTS.slice(*SAMPLE_KEYS))
      end

      Settings.new(default_samples: values["DECK_SIM_SAMPLES_DEFAULT"], min_samples: values["DECK_SIM_SAMPLES_MIN"],
                   max_samples: values["DECK_SIM_SAMPLES_MAX"], tolerance_points: values["DECK_SIM_TOLERANCE_POINTS"])
    end

    # Unset or blank is the default, silently; anything but a positive integer is logged (SIM-21).
    def self.read(env, name, default, logger)
      text = env[name]
      return default if text.blank?

      value = Integer(text, 10, exception: false)
      return value if value&.positive?

      logger.warn("#{name}: #{text.inspect} não é um inteiro positivo; usando #{default}")
      default
    end
    private_class_method :read
  end
end
