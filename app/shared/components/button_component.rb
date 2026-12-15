module Components
  # A <button> (type="button" unless given), or a link styled as one when href is given.
  # `primary` is the page's one main action (replaces the kit's .button--primary).
  class ButtonComponent < ApplicationComponent
    VARIANTS = {
      primary: "btn-primary",
      secondary: "btn-secondary",
      outline: "btn-outline-secondary",
      ghost: "btn-link",
      destructive: "btn-danger"
    }.freeze
    SIZES = { sm: "btn-sm", default: nil, lg: "btn-lg" }.freeze

    def initialize(label = nil, href: nil, variant: :primary, size: :default, type: "button", **attributes)
      @label = label
      @href = href
      @type = type
      @variant = option!(variant, VARIANTS.keys)
      @size = option!(size, SIZES.keys)
      @attributes = attributes
    end

    private
      def html_attributes
        @attributes.merge(class: class_names("btn", VARIANTS[@variant], SIZES[@size], @attributes[:class]))
      end

      def text
        content || @label
      end
  end
end
