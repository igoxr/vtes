module Components
  # A .card with an optional library or crypt tone. Slots: header (title and description),
  # body and footer; content given without the body slot goes to .card-body.
  class CardComponent < ApplicationComponent
    TONES = { library: "border-library", crypt: "border-crypt" }.freeze

    renders_one :header, ->(title:, as: :h3, description: nil) do
      tag.div(class: "card-header") do
        safe_join([
          tag.public_send(option!(as, %i[h1 h2 h3 h4 h5 h6]), title, class: "card-title"),
          (tag.p(description, class: "card-subtitle text-body-secondary") if description)
        ].compact)
      end
    end
    renders_one :body
    renders_one :footer

    def initialize(tone: nil, **attributes)
      @tone = tone && option!(tone, TONES.keys)
      @attributes = attributes
    end

    private
      def html_attributes
        @attributes.merge(class: class_names("card", TONES[@tone], @attributes[:class]))
      end

      def body_content
        body? ? body : content.presence
      end
  end
end
