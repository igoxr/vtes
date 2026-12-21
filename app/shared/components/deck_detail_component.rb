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
    # `groups` shows the lines in titled boxes; `distribution` shows the bar and the type pills.
    Section = Data.define(:id, :title, :lines, :kind, :count, :description, :summary, :groups, :distribution) do
      def initialize(id:, title:, lines:, kind: nil, count: nil, description: nil, summary: [], groups: nil, distribution: nil) = super
    end
    # One type's panel of the grouped library: its copies and its percentage of the library.
    Group = Data.define(:title, :copies, :share, :lines)
    # rows are [type, copies, percent]; `selected` is the type that narrows the list.
    Distribution = Data.define(:rows, :total, :selected)
    SummaryCard = Data.define(:title, :value, :detail)
    # One card of the page's summary: [label, value] rows and, optionally, an action below them.
    InfoCard = Data.define(:title, :rows, :action, :tone) do
      def initialize(title:, rows:, action: nil, tone: nil) = super(title:, rows: rows.select { _2.present? || _2 == false }, action:, tone:)
    end
    # One line: count and label; href when the card resolves; note for an unresolved line;
    # types (strings) and the source comment, when the source has them; `card` to show a
    # vampire's capacity, group, clans and disciplines (LAY-25); `preview` is the card the
    # line can open over the page (LAY-39). `code` is the expansion code of a precon line;
    # `quiet_types` keeps a single type for screen readers only, its icon chip standing for it;
    # `clan` shows the vampire's clans in the line.
    Line = Data.define(:count, :name, :href, :note, :types, :comment, :card, :preview, :code, :quiet_types, :clan) do
      def initialize(count:, name:, href: nil, note: nil, types: [], comment: nil, card: nil, preview: nil, code: nil, quiet_types: false, clan: true) = super
    end
    # The GET form of the header: where it goes, the text it was sent with and the page's modes
    # ([value, label]). Nothing is remembered between visits (Q18).
    Search = Data.define(:url, :q, :views, :view) do
      def initialize(url:, q:, views: [], view: nil) = super
    end

    renders_one :meta
    renders_one :admin
    renders_one :footer

    # Icon tile of each section heading.
    SECTION_ICONS = { "crypt" => :person, "library" => :copy }.freeze

    # `kicker` items are a text or a [text, style] pair; `subtitle_chip` frames the subtitle.
    def initialize(title:, kicker: nil, note: nil, subtitle: nil, badges: [], summary_cards: [], sections: [], search: nil, subtitle_chip: false)
      @title = title
      @kicker = Array(kicker).map { |item| Array(item) }.reject { _1.first.blank? }
      @subtitle_chip = subtitle_chip
      @note = note
      @subtitle = subtitle
      @badges = badges.select { _2.present? }
      @summary_cards = summary_cards.reject { _1.rows.empty? }
      @sections = sections.reject { _1.lines.empty? && _1.count.to_i.zero? }
      @search = search
    end

    private
      # Disciplines a vampire has, or the ones a library card asks for.
      def preview_disciplines(card)
        card.crypt? ? card.card_disciplines.map { _1.discipline.name }.sort : card.card_discipline_requirements.map { _1.discipline.name }.uniq.sort
      end

      def boxes(section) = section.groups || [ Group.new(title: nil, copies: nil, share: nil, lines: section.lines) ]

      def type_class(type) = "deck-type--#{type.to_s.parameterize.presence || "none"}"

      # "Cripta [12]" with the bracket highlighted; the text stays the same.
      def heading(title)
        name, bracket = title.split(/(?=\[)/, 2)
        safe_join([ name, (tag.span(bracket, class: "deck-bracket") if bracket) ].compact)
      end

      # [x, width] of each segment on a 100-wide bar, by the copies of each type.
      def segments(rows)
        sum = rows.sum { _2 }.to_f
        rows.reduce([ [], 0 ]) do |(segments, x), (_, copies, _)|
          width = (copies * 100 / sum).round(2)
          [ segments << [ x.round(2), width ], x + width ]
        end.first
      end
  end
end
