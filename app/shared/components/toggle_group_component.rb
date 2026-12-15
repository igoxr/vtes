module Components
  # A labelled btn-group of chips over one name: checkboxes (multiple) or radios (single).
  # options: [[text, value], ...]; ids are "<name>-<index>", never derived from the value.
  class ToggleGroupComponent < ApplicationComponent
    TYPES = %i[multiple single].freeze

    def initialize(name, options, selected, label: nil, type: :multiple)
      @name = name
      @options = options
      @selected = Array(selected).map(&:to_s)
      @label = label
      @type = option!(type, TYPES)
    end

    private
      def chips
        @options.each_with_index.map do |(text, value), index|
          [ text, { name: @name, value:, id: "#{@name.to_s.delete("]").tr("^-a-zA-Z0-9:.", "_")}-#{index}",
                    checked: @selected.include?(value.to_s), multiple: @type == :multiple } ]
        end
      end
  end
end
