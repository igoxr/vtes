module Components
  # Labelled field; the description and the error are tied to the input by aria-describedby.
  # The extra attributes go to the input.
  class FormFieldComponent < ApplicationComponent
    def initialize(name, value = nil, label:, type: :text, id: nil, description: nil, error: nil, **attributes)
      @name = name
      @value = value
      @label = label
      @type = type
      @id = id || name.to_s.delete("]").tr("^-a-zA-Z0-9:.", "_")
      @description = description
      @error = error
      @attributes = attributes
    end

    private
      def description_id = "#{@id}-description"
      def error_id = "#{@id}-error"

      def input_attributes
        describedby = [ (description_id if @description), (error_id if @error) ].compact.join(" ").presence
        @attributes.merge(
          class: class_names("form-control", ("is-invalid" if @error), @attributes[:class]),
          type: @type, name: @name, id: @id, value: @value,
          aria: { describedby:, invalid: ("true" if @error) }.merge(@attributes.fetch(:aria, {}))
        )
      end
  end
end
