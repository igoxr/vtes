module Components
  # One chip per discipline that cycles unselected -> basic -> superior -> unselected (LRF-04).
  # Each level the data offers (LRF-07) is a native checkbox named `param[]`: basic submits the
  # lowercase code (any level), superior the uppercase one, as the filter always did. Only the
  # current level's box is shown, right before the label; the others stay hidden and unchecked.
  # The label shows the name and the level's KRCG svg (LAY-38); the state is visually hidden text (LRF-06).
  # Without JS the chip toggles the level it shows. Without `param` it only reads: a pill
  # with the svg and name of one fixed `level` (the card page).
  class DisciplineChipComponent < ApplicationComponent
    LEVELS = %i[basic superior].freeze

    def initialize(name:, abbrev:, param: nil, levels: LEVELS, selected: [], level: nil)
      @name = name
      @abbrev = abbrev
      @param = param
      @levels = levels.map { option!(_1, LEVELS) }
      selected = Array(selected).map(&:to_s)
      @current = param ? @levels.find { selected.include?(value(_1)) } : option!(level, LEVELS)
    end

    private
      def shown
        @current || @levels.first
      end

      def value(level)
        level == :superior ? @abbrev.upcase : @abbrev.downcase
      end

      def input_id(level)
        "#{@param}-#{value(level)}"
      end

      # nil when KRCG has no svg of that level: the name stands alone.
      def icon(level)
        Components::KrcgIconComponent.discipline(@abbrev.downcase, level: level == :superior ? :superior : :inferior)
      end

      def state(level)
        t("components.discipline_chip.states.#{level || :none}")
      end

      def input(level)
        tag.input class: "btn-check", type: "checkbox", name: "#{@param}[]", value: value(level), id: input_id(level),
                  checked: level == @current, hidden: level != shown, autocomplete: "off",
                  data: { discipline_chip_target: "input", index: @levels.index(level), level_label: state(level),
                          action: "change->discipline-chip#advance" }
      end
  end
end
