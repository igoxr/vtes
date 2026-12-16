module Components
  # The detail of a deck list (TWDA deck or precon, LRF-14): title, badges as on the card page,
  # a summary of [label, value] cards and the crypt and library lists in the TWDA format
  # ("Nx name", types as badges, the source comment). Each page builds its own badges, rows and
  # lines from what it already loaded; nothing absent is shown (LRF-18). Values may be HTML.
  class DeckDetailComponent < ApplicationComponent
    # One list: its heading id and text, and its lines.
    Section = Data.define(:id, :title, :lines)
    # One line: count and label; href when the card resolves; note for an unresolved line;
    # types (strings) and the source comment, when the source has them.
    Line = Data.define(:count, :name, :href, :note, :types, :comment) do
      def initialize(count:, name:, href: nil, note: nil, types: [], comment: nil) = super
    end

    def initialize(title:, badges: [], summary: [], sections: [])
      @title = title
      @badges = badges.select { _2.present? }
      @summary = summary.select { _2.present? || _2 == false }
      @sections = sections.reject { _1.lines.empty? }
    end
  end
end
