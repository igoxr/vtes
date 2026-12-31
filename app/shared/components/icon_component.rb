module Components
  # An action or sidebar group icon of app/assets/icons (TAI-29, LAY-01: Bootstrap Icons 1.11.3, MIT,
  # plus the app's own log-out, style-profile, inventory, tag and sparkles), inlined so it takes the button's currentColor. Always decorative:
  # aria-hidden and unfocusable, the button's text or aria-label is the accessible name. Only the
  # files of that folder are names; anything else (a path, an unknown name) raises. Each file is
  # read once and kept in memory with its whitespace between tags removed, so the icon adds no
  # text to the button.
  # SPEC_DEVIATION: log-out.svg has fill="transparent", not currentColor (design.md, Biblioteca de ícones).
  # Reason: a stroke icon needs an empty fill, and the usual "none" fails STY-08, which forbids the word
  # none in the body of a signed-in page (deck_suggestions_controller_test.rb).
  class IconComponent < ApplicationComponent
    DIR = Rails.root.join("app/assets/icons")
    NAMES = DIR.glob("*.svg").map { _1.basename(".svg").to_s.to_sym }.freeze
    CACHE = Concurrent::Map.new

    def self.markup(name)
      CACHE.compute_if_absent(name) { DIR.join("#{name}.svg").read.strip.gsub(/>\s+</, "><").freeze }
    end

    def initialize(name, size: 16)
      @name = option!(name, NAMES)
      @size = Integer(size)
    end

    def call
      attributes = { class: "icon icon-#{@name}", width: @size, height: @size, "aria-hidden": "true", focusable: "false" }
      self.class.markup(@name).sub("<svg", "<svg #{tag.attributes(attributes)}").html_safe
    end
  end
end
