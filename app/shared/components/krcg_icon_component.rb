module Components
  # A KRCG discipline or card type icon (LAY-38, AD-054), copied to app/assets/krcg (NOTICE.md)
  # and inlined so it takes the text's currentColor. Decorative beside visible text; with a
  # label it is an image named by it. The factories return nil when there is no file, and the
  # view keeps the text alone. Each file is read once and kept in memory.
  class KrcgIconComponent < ApplicationComponent
    DIR = Rails.root.join("app/assets/krcg")
    FILES = DIR.glob("**/*.svg").map { _1.relative_path_from(DIR).to_s.delete_suffix(".svg") }.to_set.freeze
    CACHE = Concurrent::Map.new

    LEVELS = { inferior: "inf", superior: "sup" }.freeze
    # The KRCG files are named after the catalog abbreviation, except these (Q9 = A).
    DISCIPLINE_FILES = { "fli" => "flight", "jud" => "jus", "viz" => "vin" }.freeze
    CARD_TYPE_FILES = {
      "Master" => "master", "Action" => "action", "Action Modifier" => "modifier", "Political Action" => "political",
      "Ally" => "ally", "Combat" => "combat", "Equipment" => "equipment", "Reaction" => "reaction",
      "Reflex" => "reflex", "Retainer" => "retainer", "Power" => "power", "Conviction" => "conviction", "Event" => "event"
    }.freeze

    def self.discipline(abbrev, level: :inferior, label: nil)
      folder = LEVELS.fetch(level) { raise ArgumentError, "unknown level #{level.inspect}" }
      file = "disc/#{folder}/#{DISCIPLINE_FILES.fetch(abbrev, abbrev)}"
      new(file, kind: :discipline, label: label) if FILES.include?(file)
    end

    def self.card_type(name, label: nil)
      file = "icon/#{CARD_TYPE_FILES[name]}"
      new(file, kind: :type, label: label) if FILES.include?(file)
    end

    def self.markup(file)
      CACHE.compute_if_absent(file) { DIR.join("#{file}.svg").read.strip.gsub(/>\s+</, "><").freeze }
    end

    def initialize(file, kind:, label: nil, size: "1.125em")
      @file = file
      @kind = kind
      @label = label
      @size = size
    end

    def call
      attributes = { class: "icon icon-krcg icon-krcg--#{@kind}", width: @size, height: @size, "data-krcg": @file }
      attributes.merge!(@label ? { role: "img", "aria-label": @label } : { "aria-hidden": "true", focusable: "false" })
      self.class.markup(@file).sub("<svg", "<svg #{tag.attributes(attributes)}").html_safe
    end
  end
end
