class Deck
  # Reads and validates the simulator's query string (AD-069). Nothing here writes.
  class SimulationForm
    DEFAULT_DRAWS = { "crypt" => 4, "library" => 7 }.freeze
    DEFAULT_SAMPLES = 10_000

    attr_reader :saved_lines, :errors, :seed, :samples, :draws, :at_least, :card_ids, :section

    def initialize(deck, params)
      @params = params
      @saved_lines = deck.lines.sort_by { [ _1.card.name.downcase, _1.card.crypt_group.to_s, _1.card.id ] }
      @errors = []
    end

    def mode = (@params[:mode] if @params[:mode] == "probability")

    def valid?
      read_cards
      @samples = DEFAULT_SAMPLES
      @seed = Integer(@params[:seed].presence || "1", 10, exception: false) || 1
      if errors.empty?
        size = section_total(@section)
        @draws = Integer(@params[:n].presence || "", 10, exception: false) || [ DEFAULT_DRAWS.fetch(@section), size ].min
        @at_least = Integer(@params[:k].presence || "1", 10, exception: false) || 1
      end
      errors.empty?
    end

    def checked?(card) = Array(@params[:cards]).include?(card.id.to_s)

    private

    def section_total(section) = @saved_lines.select { _1.card.kind == section }.sum(&:quantity)

    def read_cards
      wanted = Array(@params[:cards]).to_set
      chosen = @saved_lines.map(&:card).select { wanted.include?(_1.id.to_s) }
      return errors << error(:no_cards) if chosen.empty?

      kinds = chosen.map(&:kind).uniq
      return errors << error(:mixed_sections) if kinds.size > 1

      @section = kinds.first
      @card_ids = chosen.map(&:id).to_set
    end

    def error(key, **) = I18n.t("deck_simulations.errors.#{key}", **)
  end
end
