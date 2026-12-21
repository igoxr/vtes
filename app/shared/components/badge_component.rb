module Components
  # A short label; never a control. A tone (library or crypt) replaces the variant's colors.
  class BadgeComponent < ApplicationComponent
    VARIANTS = {
      default: "text-bg-primary",
      secondary: "text-bg-secondary",
      outline: "border border-secondary text-body",
      bare: nil # the caller's class colors it: no utility with !important in the way
    }.freeze
    TONES = { library: "text-bg-library", crypt: "text-bg-crypt" }.freeze

    def initialize(text, variant: :default, tone: nil, **attributes)
      @text = text
      @variant = option!(variant, VARIANTS.keys)
      @tone = tone && option!(tone, TONES.keys)
      @attributes = attributes
    end

    private
      def html_attributes
        @attributes.merge(class: class_names("badge", TONES[@tone] || VARIANTS[@variant], @attributes[:class]))
      end
  end
end
