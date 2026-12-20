module Components
  # The detail of a deck list (TWDA deck or precon, LRF-14): header with title, badges and
  # search, a summary of [label, value] cards and the crypt and library sections in the TWDA
  # format ("Nx name", types as badges, the source comment). Slots: `admin` before the sections,
  # `footer` after them. Each page builds its own badges, rows and lines from what it already
  # loaded; nothing absent is shown (LRF-18). Values may be HTML.
  class DeckDetailComponent < ApplicationComponent
    # One list: its heading id and text, its lines and, above them, a description and summary
    # cards. `count` is the section's total before any filter: a section with cards stays when
    # the filter leaves it no line.
    Section = Data.define(:id, :title, :lines, :kind, :count, :description, :summary) do
      def initialize(id:, title:, lines:, kind: nil, count: nil, description: nil, summary: []) = super
    end
    SummaryCard = Data.define(:title, :value, :detail)
    # One line: count and label; href when the card resolves; note for an unresolved line;
    # types (strings) and the source comment, when the source has them.
    Line = Data.define(:count, :name, :href, :note, :types, :comment) do
      def initialize(count:, name:, href: nil, note: nil, types: [], comment: nil) = super
    end
    # The GET form of the header: where it goes and the text it was sent with.
    Search = Data.define(:url, :q)

    renders_one :admin
    renders_one :footer

    def initialize(title:, kicker: nil, note: nil, subtitle: nil, badges: [], summary_cards: [], sections: [], search: nil)
      @title = title
      @kicker = kicker
      @note = note
      @subtitle = subtitle
      @badges = badges.select { _2.present? }
      @summary_cards = summary_cards.select { _2.present? || _2 == false }
      @sections = sections.reject { _1.lines.empty? && _1.count.to_i.zero? }
      @search = search
    end
  end
end
