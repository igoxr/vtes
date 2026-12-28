class Deck
  # Reads and validates the simulator's query string (AD-069). Nothing here writes.
  class SimulationForm
    DEFAULT_DRAWS = { "crypt" => 4, "library" => 7 }.freeze
    MAX_SECTION_CARDS = 200
    MAX_DISTINCT_CARDS = 200
    MAX_ADD_LINES = 50
    ADD_LINE = /\A(\d{1,3})\s*x\s+(.+)\z/i
    QUANTITY = /\A\d{1,3}\z/
    SEED = /\A\d{1,18}\z/
    NUMBER = /\A\d{1,9}\z/
    MODES = %w[probability crypt].freeze
    FIELDS = %w[mode seed samples n k add].freeze

    # A card of the form: its saved copies (0 when only added), the variant's and what its field shows.
    Row = Data.define(:card, :saved, :quantity, :field)
    Line = Data.define(:card, :quantity)

    attr_reader :saved_lines, :rows, :errors, :seed, :samples, :draws, :at_least, :card_ids, :section, :settings

    def initialize(deck, params, settings: SimulationSettings.current)
      @params = params
      @settings = settings
      @saved_lines = deck.lines.sort_by { [ _1.card.name.downcase, _1.card.crypt_group.to_s, _1.card.id ] }
      @errors = []
      @variant_errors = []
      build_variant
    end

    def variant_lines = @rows.map { Line.new(card: _1.card, quantity: _1.quantity) }

    def variant? = @rows.any? { _1.saved != _1.quantity }

    def mode = MODES.find { _1 == @params[:mode] }

    # Over a limit, the screen shows only the message: the form itself would not fit a query (SIM-24).
    def blocked? = too_big?(@saved_lines)

    def limit_message = error(:too_big, max: MAX_SECTION_CARDS, distinct: MAX_DISTINCT_CARDS)

    def valid?
      return false if blocked?

      errors.concat(@variant_errors)
      add_error(:too_big, max: MAX_SECTION_CARDS, distinct: MAX_DISTINCT_CARDS) if too_big?(variant_lines, distinct: @rows.size)
      @samples = read_samples
      @seed = read_seed
      if mode == "crypt"
        check_crypt
      else
        read_cards
        read_draws if @section
      end
      errors.empty?
    end

    # What a field shows: what was sent, or nothing when it was not a text.
    def value(name) = text(name).to_s

    def checked?(card) = list(:cards).include?(card.id.to_s)

    # A blank seed is filled in the address of the result (SIM-12), and a quantity
    # equal to the saved one leaves it (AD-069).
    def canonical? = value(:seed).present? && quantities.size == changed_quantities.size

    def canonical_params(seed: SecureRandom.random_number(10**9))
      FIELDS.to_h { [ _1, value(_1) ] }.merge("seed" => value(:seed).presence || seed, "cards" => list(:cards), "qty" => changed_quantities).compact_blank
    end

    private

    def too_big?(lines, distinct: lines.size)
      distinct > MAX_DISTINCT_CARDS ||
        lines.group_by { _1.card.kind }.values.any? { |section| section.sum(&:quantity) > MAX_SECTION_CARDS }
    end

    # The submitted variant quantities, by card id as text.
    def quantities
      value = @params[:qty]
      value.respond_to?(:to_unsafe_h) ? value.to_unsafe_h : {}
    end

    def changed_quantities
      saved = @saved_lines.to_h { [ _1.card.id.to_s, _1.quantity ] }
      quantities.select { |id, text| saved.key?(id) && text.is_a?(String) && text != "" && text.to_i != saved[id] }
    end

    # The saved lines with the submitted quantities and the added lines (SIM-16). Nothing is written.
    def build_variant
      @variant_errors << error(:invalid_qty) if @params[:qty] && !@params[:qty].respond_to?(:to_unsafe_h)

      rows = @saved_lines.to_h do |line|
        sent = quantities[line.card.id.to_s]
        quantity = line.quantity
        if sent.is_a?(String) && sent.match?(QUANTITY)
          quantity = sent.to_i
        elsif sent && sent != ""
          @variant_errors << error(:invalid_card_quantity, card: Catalog::CardReference.label(line.card))
        end
        [ line.card.id, Row.new(card: line.card, saved: line.quantity, quantity:, field: sent.is_a?(String) ? sent : line.quantity.to_s) ]
      end

      added_cards.each do |card, copies, text|
        row = rows[card.id] || Row.new(card:, saved: 0, quantity: 0, field: nil)
        total = row.quantity + copies
        if total > DeckCard::QUANTITY_RANGE.max
          @variant_errors << error(:add_total, line: text, max: DeckCard::QUANTITY_RANGE.max)
        else
          rows[card.id] = row.with(quantity: total)
        end
      end

      @rows = rows.values
    end

    # [ card, copies, line ] of each "2x Name" line that names exactly one active card (SIM-17).
    def added_cards
      lines = add_lines
      parsed = lines.filter_map do |line|
        match = ADD_LINE.match(line)
        next @variant_errors << error(:add_unreadable, line:) && nil unless match && match[1].to_i.positive?

        references = %w[crypt library].map { Catalog::CardReference.parse(_1, match[2]) }
        [ line, match[1].to_i, references ]
      end
      found = Catalog::CardReference.resolve(parsed.flat_map { _3 })

      parsed.filter_map do |line, copies, references|
        cards = references.flat_map { Array(found[_1]) }.grep(Card).reject(&:retired_at)
        next [ cards.first, copies, line ] if cards.one?

        @variant_errors << error(cards.empty? ? :add_unknown : :add_ambiguous, line:)
        nil
      end
    end

    def add_lines
      text = text(:add)
      if text.nil? || !text.valid_encoding? || text.include?("\0")
        @variant_errors << error(:add_invalid)
        return []
      end

      lines = text.split(/\r\n|\r|\n/).map(&:strip).reject(&:empty?)
      return lines if lines.size <= MAX_ADD_LINES

      @variant_errors << error(:add_too_long, max: MAX_ADD_LINES)
      []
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

    def check_crypt
      short = [ @saved_lines, variant_lines ].any? do |lines|
        lines.select { _1.card.crypt? }.sum(&:quantity) < Simulator::CRYPT_DRAW
      end
      add_error(:short_crypt, total: Simulator::CRYPT_DRAW) if short
    end

    def read_cards
      cards = @rows.map(&:card)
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

    # The smaller of the two versions: n must fit both.
    def section_size
      [ @saved_lines, variant_lines ].map { |lines| lines.select { _1.card.kind == @section }.sum(&:quantity) }.min
    end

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
