class Deck
  # Reads and validates the simulator's query string (AD-069). Nothing here writes.
  class SimulationForm
    DEFAULT_DRAWS = { "crypt" => 4, "library" => 7 }.freeze
    MAX_SECTION_CARDS = 200
    MAX_DISTINCT_CARDS = 200
    SEED = /\A\d{1,18}\z/
    NUMBER = /\A\d{1,9}\z/
    MODES = %w[probability].freeze
    FIELDS = %w[mode seed samples n k].freeze

    attr_reader :saved_lines, :errors, :seed, :samples, :draws, :at_least, :card_ids, :section, :settings

    def initialize(deck, params, settings: SimulationSettings.current)
      @params = params
      @settings = settings
      @saved_lines = deck.lines.sort_by { [ _1.card.name.downcase, _1.card.crypt_group.to_s, _1.card.id ] }
      @errors = []
    end

    def mode = MODES.find { _1 == @params[:mode] }

    # Over a limit, the screen shows only the message: the form itself would not fit a query (SIM-24).
    def blocked? = too_big?(@saved_lines)

    def limit_message = error(:too_big, max: MAX_SECTION_CARDS, distinct: MAX_DISTINCT_CARDS)

    def valid?
      return false if blocked?

      @samples = read_samples
      @seed = read_seed
      read_cards
      read_draws if @section
      errors.empty?
    end

    # What a field shows: what was sent, or nothing when it was not a text.
    def value(name) = text(name).to_s

    def checked?(card) = list(:cards).include?(card.id.to_s)

    # A blank seed is filled in the address of the result (SIM-12).
    def canonical? = value(:seed).present?

    def canonical_params(seed: SecureRandom.random_number(10**9))
      FIELDS.to_h { [ _1, value(_1) ] }.merge("seed" => value(:seed).presence || seed, "cards" => list(:cards)).compact_blank
    end

    private

    def too_big?(lines)
      lines.size > MAX_DISTINCT_CARDS ||
        lines.group_by { _1.card.kind }.values.any? { |section| section.sum(&:quantity) > MAX_SECTION_CARDS }
    end

    # nil when the parameter came as something other than a text.
    def text(name)
      value = @params[name]
      return "" if value.nil?

      value if value.is_a?(String)
    end

    def list(name)
      value = @params[name]
      value.is_a?(Array) ? value.grep(String) : []
    end

    def read_samples
      return settings.default_samples if text(:samples) == ""

      samples = number(:samples)
      if samples && samples > settings.max_samples
        add_error(:samples_above_max, max: settings.max_samples)
      elsif samples.nil? || samples < settings.min_samples
        add_error(:invalid_samples, min: settings.min_samples, max: settings.max_samples)
      end
      samples
    end

    def read_seed
      seed = text(:seed)
      return if seed == ""
      return seed.to_i if seed&.match?(SEED)

      add_error(:invalid_seed)
      nil
    end

    def read_cards
      cards = @saved_lines.map(&:card)
      wanted = list(:cards).to_set
      chosen = cards.select { wanted.include?(_1.id.to_s) }
      return add_error(:invalid_cards) if @params[:cards] && (!@params[:cards].is_a?(Array) || wanted.size != chosen.size)
      return add_error(:no_cards) if chosen.empty?

      kinds = chosen.map(&:kind).uniq
      return add_error(:mixed_sections) if kinds.size > 1

      @section = kinds.first
      @card_ids = chosen.map(&:id).to_set
    end

    def read_draws
      size = section_size
      @draws = bounded(:n, default: [ DEFAULT_DRAWS.fetch(@section), size ].min, max: size)
      add_error(:invalid_draws, max: size) unless @draws

      @at_least = bounded(:k, default: 1, max: @draws || size)
      add_error(:invalid_at_least, max: @draws || size) unless @at_least
    end

    def section_size = @saved_lines.select { _1.card.kind == @section }.sum(&:quantity)

    # An integer from 1 to max, the default when blank, otherwise nil.
    def bounded(name, default:, max:)
      value = text(name) == "" ? default : number(name)
      value if value&.between?(1, max)
    end

    def number(name)
      value = text(name)
      value.to_i if value&.match?(NUMBER)
    end

    def error(key, **) = I18n.t("deck_simulations.errors.#{key}", **)

    def add_error(key, **)
      errors << error(key, **)
      nil
    end
  end
end
