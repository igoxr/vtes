module Components
  # A <button> (type="button" unless given), or a link styled as one when href is given.
  # `primary` is the page's one main action. `icon:` (a name of IconComponent) puts the
  # aria-hidden icon before the text, which stays the accessible name; with no text the button is
  # icon-only and must carry aria: { label: } and title:, or rendering raises (TAI-29).
  class ButtonComponent < ApplicationComponent
    VARIANTS = {
      primary: "btn-primary",
      secondary: "btn-secondary",
      outline: "btn-outline-secondary",
      ghost: "btn-link",
      destructive: "btn-danger"
    }.freeze
    SIZES = { sm: "btn-sm", default: nil, lg: "btn-lg" }.freeze

    def initialize(label = nil, href: nil, variant: :primary, size: :default, type: "button", icon: nil, **attributes)
      @label = label
      @icon = IconComponent.new(icon) if icon
      @href = href
      @type = type
      @variant = option!(variant, VARIANTS.keys)
      @size = option!(size, SIZES.keys)
      @attributes = attributes
    end

    def before_render
      return unless @icon && text.blank?
      label = @attributes.dig(:aria, :label) || @attributes[:"aria-label"]
      raise ArgumentError, "an icon-only button needs aria: { label: } and title:" if label.blank? || @attributes[:title].blank?
    end

    private
      def html_attributes
        @attributes.merge(class: class_names("btn", VARIANTS[@variant], SIZES[@size], @attributes[:class]))
      end

      def text
        content || @label
      end

      def body
        return text unless @icon
        text.blank? ? render(@icon) : safe_join([ render(@icon), tag.span(text) ])
      end
  end
end
